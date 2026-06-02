import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ Ajouté pour le FutureBuilder Firestore

import '../../core/app_colors.dart';
import '../../core/extensions.dart';         
import '../../models/message_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/chat_service.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/chat_input_bar.dart';
import '../../widgets/avatar_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;
  final String conversationName;
  final bool   isGroup;

  const ChatScreen({
    required this.conversationId,
    required this.conversationName,
    this.isGroup = false,
    super.key,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _msgCtrl     = TextEditingController();
  final _scrollCtrl  = ScrollController();
  bool   _sendLoading = false;

  @override
  void initState() {
    super.initState();
    // Subscribe to FCM topic for this conv
    NotificationService.instance
        .subscribeToConv(widget.conversationId);
    // Mark as read when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(currentUidProvider);
      ChatService.instance.markAsRead(widget.conversationId, uid);
    });
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendText() async {
    final content = _msgCtrl.text.trim();
    if (content.isEmpty) return;
    _msgCtrl.clear();
    setState(() => _sendLoading = true);
    try {
      final uid  = ref.read(currentUidProvider);
      final user = ref.read(currentUserProvider).asData?.value;
      await ChatService.instance.sendMessage(
        convId:     widget.conversationId,
        senderId:   uid,
        senderName: user?.displayName ?? '',
        content:    content,
      );
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToBottom());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to send: $e')));
      }
    } finally {
      if (mounted) setState(() => _sendLoading = false);
    }
  }

  Future<void> _sendImage() async {
    final attachment = await StorageService.instance
        .pickAndUploadImage(widget.conversationId);
    if (attachment == null) return;
    final uid  = ref.read(currentUidProvider);
    final user = ref.read(currentUserProvider).asData?.value;
    await ChatService.instance.sendMessage(
      convId:      widget.conversationId,
      senderId:    uid,
      senderName:  user?.displayName ?? '',
      content:     '📷 Photo',
      type:        MessageType.image,
      attachments: [attachment],
    );
  }

  Future<void> _sendFile() async {
    final attachment = await StorageService.instance
        .pickAndUploadFile(widget.conversationId);
    if (attachment == null) return;
    final uid  = ref.read(currentUidProvider);
    final user = ref.read(currentUserProvider).asData?.value;
    await ChatService.instance.sendMessage(
      convId:      widget.conversationId,
      senderId:    uid,
      senderName:  user?.displayName ?? '',
      content:     attachment.name,
      type:        MessageType.file,
      attachments: [attachment],
    );
  }

  // ✅ MÉTHODE CORRIGÉE : Charge les utilisateurs en direct sans passer par un provider
  void _showAddMemberDialog(BuildContext context, WidgetRef ref, String conversationId) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Add Member'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: FutureBuilder<QuerySnapshot>(
              future: FirebaseFirestore.instance.collection('users').get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('No users found'));
                }

                final currentUid = ref.read(currentUidProvider);

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final d = docs[index].data() as Map<String, dynamic>;
                    final uid = docs[index].id; 
                    final displayName = d['displayName'] ?? 'Unknown';
                    final photoUrl = d['photoUrl'];

                    // Ne pas s'afficher soi-même dans la liste d'ajout
                    if (uid == currentUid) return const SizedBox.shrink();

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                        child: photoUrl == null ? Text(displayName[0].toUpperCase()) : null,
                      ),
                      title: Text(displayName),
                      trailing: const Icon(Icons.person_add, color: Colors.green),
                      onTap: () async {
                        try {
                          Navigator.pop(dialogCtx); // Ferme le popup
                          
                          await ChatService.instance.addUserToGroup(
                            conversationId: conversationId,
                            userUid: uid,
                          );

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('$displayName added successfully!')),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid      = ref.watch(currentUidProvider);
    final messages = ref.watch(
        messagesProvider(widget.conversationId));

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration:
              BoxDecoration(gradient: AppColors.headerGradient)),
        leadingWidth: 36,
        title: Row(children: [
          AvatarWidget(
            name: widget.conversationName,
            size: 34,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.conversationName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(widget.isGroup ? 'Group' : 'Online',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 11)),
              ],
            ),
          ),
        ]),
        actions: [
          // Notes button
          IconButton(
            icon:    const Icon(Icons.sticky_note_2_outlined),
            tooltip: 'Notes',
            onPressed: () => context.push(
              '/chat/${widget.conversationId}/notes'
              '?name=${Uri.encodeComponent(widget.conversationName)}',
            ),
          ),
          if (widget.isGroup)
            IconButton(
              icon:    const Icon(Icons.group_outlined),
              onPressed: () => context.push(
                  '/chat/${widget.conversationId}/group-info'),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) async {
              switch (value) {
                case 'add_member': // ✅ Déclenche la méthode créée ci-dessus
                  _showAddMemberDialog(context, ref, widget.conversationId);
                  break;

                case 'search':
                  break;

                case 'mute':
                  context.showSnack('Conversation muée');
                  break;

                case 'clear':
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Effacer la discussion ?'),
                      content: const Text(
                        'Tous les messages seront supprimés.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text('Annuler'),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text(
                            'Effacer',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await ChatService.instance
                        .deleteConversation(
                            widget.conversationId);

                    if (mounted) context.go('/');
                  }

                  break;

                case 'delete':
                  await ChatService.instance
                      .deleteConversation(
                          widget.conversationId);

                  if (mounted) context.go('/');

                  break;
              }
            },

            itemBuilder: (_) => [
              // ✅ Option ajoutée dynamiquement si c'est un groupe
              if (widget.isGroup)
                const PopupMenuItem(
                  value: 'add_member',
                  child: Row(
                    children: [
                      Icon(Icons.person_add_alt_1_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('Add member'),
                    ],
                  ),
                ),

              const PopupMenuItem(
                value: 'search',
                child: Row(
                  children: [
                    Icon(Icons.search, size: 18),
                    SizedBox(width: 8),
                    Text('Rechercher'),
                  ],
                ),
              ),

              const PopupMenuItem(
                value: 'mute',
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text('Muet'),
                  ],
                ),
              ),

              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(
                      Icons.cleaning_services_outlined,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text('Effacer la discussion'),
                  ],
                ),
              ),

              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Supprimer',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      backgroundColor: AppColors.cream,
      body: Column(children: [
        // Messages list
        Expanded(
          child: messages.when(
            loading: () => const Center(
                child: CircularProgressIndicator(
                    color: AppColors.burgundy)),
            error: (e, _) => Center(
                child: Text('Error loading messages: $e')),
            data: (msgs) {
              WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _scrollToBottom());
              if (msgs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline,
                          size: 56,
                          color: AppColors.brown.withValues(alpha: 0.3)),
                      const SizedBox(height: 12),
                      Text('Say hello! 👋',
                          style: TextStyle(
                              color:
                                  AppColors.brown.withValues(alpha: 0.5),
                              fontSize: 16)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollCtrl,
                padding:    const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 8),
                itemCount:  msgs.length,
                itemBuilder: (_, i) {
                  final msg    = msgs[i];
                  final isMine = msg.senderId == uid;

                  // Date separator
                  final showDate = i == 0 ||
                      !msg.timestamp
                          .isSameDay(msgs[i - 1].timestamp);

                  return Column(
                    children: [
                      if (showDate)
                        _DateSeparator(
                            label: msg.timestamp.dateLabel),
                      MessageBubble(
                        message:        msg,
                        isMine:         isMine,
                        showSenderName: widget.isGroup && !isMine,
                        onNoteTap: (noteId) => context.push(
                          '/chat/${widget.conversationId}/notes'
                          '?name=${Uri.encodeComponent(widget.conversationName)}',
                        ),
                        onMediaTap: (url, isImage) async {
                          if (isImage) {
                            context.push(
                              '/media?url=${Uri.encodeComponent(url)}'
                              '&isImage=true',
                            );
                          } else {
                            final uri = Uri.parse(url);

                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          }
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),

        // Input bar
        ChatInputBar(
          controller:  _msgCtrl,
          onSend:      _sendText,
          onImagePick: _sendImage,
          onFilePick:  _sendFile,
          onNoteAdd:   () => context.push(
            '/chat/${widget.conversationId}/notes/editor'
            '?name=${Uri.encodeComponent(widget.conversationName)}',
          ),
          isLoading: _sendLoading,
        ),
      ]),
    );
  }
}

class _DateSeparator extends StatelessWidget {
  final String label;
  const _DateSeparator({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Expanded(child: Divider(color: AppColors.brown.withValues(alpha: 0.2))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color:        AppColors.creamDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color:    AppColors.brown.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500)),
          ),
        ),
        Expanded(child: Divider(color: AppColors.brown.withValues(alpha: 0.2))),
      ]),
    );
  }
}