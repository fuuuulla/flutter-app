import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/app_colors.dart';
import '../core/extensions.dart';
import '../models/conversation_model.dart';
import 'avatar_widget.dart';

class ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final String currentUid;
  final String otherUserName;
  final String? otherUserPhoto;
  final bool otherUserOnline;
  final VoidCallback onTap;

  const ConversationTile({
    required this.conversation,
    required this.currentUid,
    required this.otherUserName,
    required this.onTap,
    this.otherUserPhoto,
    this.otherUserOnline = false,
    super.key,
  });

  String get displayName =>
      conversation.isGroup ? (conversation.name ?? 'Group') : otherUserName;

  @override
  Widget build(BuildContext context) {
    final unread       = conversation.unreadFor(currentUid);
    final lastMsg      = conversation.lastMessage;
    final hasUnread    = unread > 0;

    return InkWell(
      onTap:         onTap,
      borderRadius:  BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        margin:  const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasUnread
                ? AppColors.burgundy.withValues(alpha: 0.3)
                : AppColors.creamDark.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color:  Colors.black.withValues(alpha: 0.04),
              blurRadius: 6, offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(children: [
          // Avatar
          AvatarWidget(
            name:       displayName,
            photoUrl:   conversation.isGroup ? conversation.photoUrl : otherUserPhoto,
            size:       46,
            showOnline: conversation.isDirect,
            isOnline:   otherUserOnline,
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(
                      displayName,
                      style: TextStyle(
                        fontSize:   15,
                        fontWeight: hasUnread
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: AppColors.darkSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (lastMsg != null)
                    Text(
                      lastMsg.timestamp.chatTime,
                      style: TextStyle(
                        fontSize: 11,
                        color: hasUnread
                            ? AppColors.burgundy
                            : AppColors.brown.withValues(alpha: 0.6),
                        fontWeight: hasUnread
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(
                    child: Text(
                      lastMsg?.text ?? 'No messages yet',
                      style: TextStyle(
                        fontSize: 13,
                        color: hasUnread
                            ? AppColors.darkSurface.withValues(alpha: 0.8)
                            : AppColors.brown.withValues(alpha: 0.6),
                        fontWeight: hasUnread
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasUnread)
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: const BoxDecoration(
                        color:       AppColors.burgundy,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Center(
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color:      Colors.white,
                            fontSize:   10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}