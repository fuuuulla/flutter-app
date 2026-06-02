import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';
import '../../models/conversation_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart'; // Ajouté pour appeler la création de groupe
import '../../widgets/avatar_widget.dart';
import '../../widgets/conversation_tile.dart';
import '../../widgets/search_bar_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 30));

      if (mounted) {
        setState(() {});
      }

      return mounted;
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).asData?.value;
    final allConvs    = ref.watch(conversationsProvider).asData?.value ?? [];

    List<ConversationModel> filter(String type) {
      List<ConversationModel> list;
      if (type == 'groups') {
        list = allConvs.where((c) => c.isGroup).toList();
      } else if (type == 'direct') {
        list = allConvs.where((c) => c.isDirect).toList();
      } else {
        list = allConvs;
      }

      if (_searchQuery.isNotEmpty) {
        list = list
            .where((c) => (c.name ?? '')
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
            .toList();
      }
      return list;
    }

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
            decoration: BoxDecoration(gradient: AppColors.headerGradient)),
        title: Row(children: [
          AvatarWidget(
            name: currentUser?.displayName ?? '',
            photoUrl: currentUser?.photoUrl,
            size: 32,
          ),
          const SizedBox(width: 10),
          const Text('chatnotes'),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (v) {
              if (v == 'new_group') _showNewGroupDialog(context, ref); // Passé le ref ici
              if (v == 'profile') context.push('/profile');
              if (v == 'settings') context.push('/settings');
              if (v == 'logout') _logout(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'new_group', child: Text('New group')),
              PopupMenuItem(value: 'profile', child: Text('Profile')),
              PopupMenuItem(value: 'settings', child: Text('Settings')),
              PopupMenuItem(value: 'logout', child: Text('Log out')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(90),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: SearchBarWidget(
                hint: 'Search conversations...',
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.gold,
              labelColor: AppColors.gold,
              unselectedLabelColor: Colors.white60,
              labelStyle: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500),
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Groups'),
                Tab(text: 'Direct'),
              ],
            ),
          ]),
        ),
      ),
      backgroundColor: AppColors.cream,
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _ConvList(
              conversations: filter('all'), currentUid: currentUser?.uid ?? ''),
          _ConvList(
              conversations: filter('groups'),
              currentUid: currentUser?.uid ?? ''),
          _ConvList(
              conversations: filter('direct'),
              currentUid: currentUser?.uid ?? ''),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/search'),
        tooltip: 'New conversation',
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Log out', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await AuthService.instance.logout();
    }
  }

  // Méthode mise à jour pour gérer dynamiquement la création avec Firebase
  void _showNewGroupDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('New Group'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Group name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final currentUid = ref.read(currentUidProvider);
              final groupName = ctrl.text.trim();

              if (groupName.isNotEmpty && currentUid != null) {
                try {
                  // Ferme la boîte de dialogue
                  Navigator.pop(dialogCtx);

                  // Appel direct à ton service Firebase pour injecter la conversation de type 'group'
                  await ChatService.instance.createGroupConversation(
                    groupName: groupName,
                    creatorUid: currentUid,
                  );

                  // Notification visuelle de succès
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Group "$groupName" created successfully!')),
                    );
                  }
                } catch (e) {
                  print("Erreur création groupe: $e");
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to create group: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              }
            },
            child: const Text('Create'), // Changé de 'Next' à 'Create'
          ),
        ],
      ),
    );
  }
}

class _ConvList extends ConsumerWidget {
  final List<ConversationModel> conversations;
  final String currentUid;

  const _ConvList({required this.conversations, required this.currentUid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline,
                size: 64, color: AppColors.brown.withValues(alpha: 0.3)),
            const SizedBox(height: 12),
            Text('No conversations yet',
                style: TextStyle(
                    color: AppColors.brown.withValues(alpha: 0.5),
                    fontSize: 16)),
            const SizedBox(height: 6),
            Text('Tap + to start chatting',
                style: TextStyle(
                    color: AppColors.brown.withValues(alpha: 0.4),
                    fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: conversations.length,
      itemBuilder: (ctx, i) {
        final conv = conversations[i];
        return _ConvTileLoader(
          conversation: conv,
          currentUid: currentUid,
          onTap: () => context.push(
            '/chat/${conv.id}',
            extra: {'name': conv.name ?? '', 'group': conv.isGroup},
          ),
        );
      },
    );
  }
}

class _ConvTileLoader extends ConsumerWidget {
  final ConversationModel conversation;
  final String currentUid;
  final VoidCallback onTap;

  const _ConvTileLoader(
      {required this.conversation,
      required this.currentUid,
      required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (conversation.isDirect) {
      final otherId = conversation.members
          .firstWhere((id) => id != currentUid, orElse: () => '');
      final otherAsync = ref.watch(userByIdProvider(otherId));
      final other = otherAsync.asData?.value;

      return ConversationTile(
        conversation: conversation,
        currentUid: currentUid,
        otherUserName: other?.displayName ?? '...',
        otherUserPhoto: other?.photoUrl,
        otherUserOnline: other?.isOnline ?? false,
        onTap: () {
          context.push(
            '/chat/${conversation.id}?name=${Uri.encodeComponent(other?.displayName ?? '')}&group=false',
          );
        },
      );
    }

    return ConversationTile(
      conversation: conversation,
      currentUid: currentUid,
      otherUserName: conversation.name ?? 'Group',
      otherUserPhoto: conversation.photoUrl,
      onTap: () {
        context.push(
          '/chat/${conversation.id}?name=${Uri.encodeComponent(conversation.name ?? 'Group')}&group=true',
        );
      },
    );
  }
}