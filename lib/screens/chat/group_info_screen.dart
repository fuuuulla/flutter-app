import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/chat_service.dart';
import '../../widgets/avatar_widget.dart';

class GroupInfoScreen extends ConsumerWidget {
  final String conversationId;
  const GroupInfoScreen({required this.conversationId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUid = ref.watch(currentUidProvider);

    return FutureBuilder(
      future: ChatService.instance.getConversation(conversationId),
      builder: (ctx, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(
                child: CircularProgressIndicator(
                    color: AppColors.burgundy)));
        }
        final conv = snap.data!;
        final isAdmin = conv.admins.contains(currentUid);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Group Info'),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                  gradient: AppColors.headerGradient)),
          ),
          body: ListView(
            children: [
              // Group header
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 24),
                color: Colors.white,
                child: Column(children: [
                  AvatarWidget(
                      name:    conv.name ?? 'Group',
                      photoUrl: conv.photoUrl,
                      size:    72),
                  const SizedBox(height: 12),
                  Text(conv.name ?? 'Group',
                      style: const TextStyle(
                          fontSize:   20,
                          fontWeight: FontWeight.w600,
                          color:      AppColors.burgundyDark)),
                  Text('${conv.members.length} members',
                      style: TextStyle(
                          fontSize: 13,
                          color: AppColors.brown.withValues(alpha: 0.6))),
                ]),
              ),

              const SizedBox(height: 8),

              // Members header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text('Members',
                    style: TextStyle(
                        fontSize:   12,
                        fontWeight: FontWeight.w600,
                        color:      AppColors.brown.withValues(alpha: 0.6),
                        letterSpacing: 0.8)),
              ),

              // Members list
              ...conv.members.map((uid) => _MemberTile(
                    uid:       uid,
                    isAdmin:   conv.admins.contains(uid),
                    isCurrent: uid == currentUid,
                    canRemove: isAdmin && uid != currentUid,
                    onRemove:  () => ChatService.instance
                        .removeMemberFromGroup(conversationId, uid),
                  )),

              const SizedBox(height: 16),

              // Leave group
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await ChatService.instance
                        .removeMemberFromGroup(
                            conversationId, currentUid);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.exit_to_app,
                      color: Colors.red),
                  label: const Text('Leave Group',
                      style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _MemberTile extends ConsumerWidget {
  final String   uid;
  final bool     isAdmin;
  final bool     isCurrent;
  final bool     canRemove;
  final VoidCallback? onRemove;

  const _MemberTile({
    required this.uid,
    required this.isAdmin,
    required this.isCurrent,
    required this.canRemove,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userByIdProvider(uid));
    final user      = userAsync.asData?.value;

    return ListTile(
      leading: AvatarWidget(
        name:      user?.displayName ?? '...',
        photoUrl:  user?.photoUrl,
        size:      42,
        showOnline: true,
        isOnline:   user?.isOnline ?? false,
      ),
      title: Row(children: [
        Text(
          isCurrent
              ? '${user?.displayName ?? '...'} (You)'
              : (user?.displayName ?? '...'),
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        if (isAdmin) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color:        AppColors.gold.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text('Admin',
                style: TextStyle(
                    fontSize: 10,
                    color:    AppColors.brown,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ]),
      subtitle: Text(user?.email ?? '',
          style: const TextStyle(fontSize: 12)),
      trailing: canRemove
          ? IconButton(
              icon: const Icon(Icons.remove_circle_outline,
                  color: Colors.red, size: 20),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title:   const Text('Remove member?'),
                    content: Text(
                        'Remove ${user?.displayName} from group?'),
                    actions: [
                      TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text('Cancel')),
                      TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text('Remove',
                              style:
                                  TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) onRemove?.call();
              },
            )
          : null,
    );
  }
}