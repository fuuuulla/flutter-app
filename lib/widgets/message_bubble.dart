import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/app_colors.dart';
import '../core/extensions.dart';
import '../models/message_model.dart';
import 'note_pill_widget.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool         isMine;
  final bool         showSenderName;
  final void Function(String noteId)? onNoteTap;
  final void Function(String url, bool isImage)? onMediaTap;

  const MessageBubble({
    required this.message,
    required this.isMine,
    this.showSenderName = false,
    this.onNoteTap,
    this.onMediaTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Note messages render centered
    if (message.isNote) {
      return NotePillWidget(
        noteTitle: message.noteTitle ?? message.content,
        noteId:    message.noteId ?? '',
        onTap:     message.noteId != null
            ? () => onNoteTap?.call(message.noteId!)
            : null,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment:
            isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine) const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: isMine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Sender name for groups
                if (showSenderName && !isMine)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: Text(
                      message.senderName,
                      style: const TextStyle(
                          fontSize: 11,
                          color:    AppColors.brown,
                          fontWeight: FontWeight.w500),
                    ),
                  ),

                // Bubble
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72),
                  decoration: BoxDecoration(
                    color: isMine
                        ? AppColors.burgundy
                        : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft:     const Radius.circular(16),
                      topRight:    const Radius.circular(16),
                      bottomLeft:  Radius.circular(isMine ? 16 : 4),
                      bottomRight: Radius.circular(isMine ? 4 : 16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:      Colors.black.withValues(alpha: 0.06),
                        blurRadius: 4,
                        offset:     const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildContent(context),
                ),
              ],
            ),
          ),
          if (isMine) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.image:
        return _buildImage(context);
      case MessageType.file:
        return _buildFile();
      default:
        return _buildText();
    }
  }

  Widget _buildText() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          message.content,
          style: TextStyle(
            color:    isMine ? Colors.white : AppColors.darkSurface,
            fontSize: 14,
            height:   1.45,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.timestamp.fullTime,
              style: TextStyle(
                fontSize: 10,
                color: isMine
                    ? Colors.white.withValues(alpha: 0.6)
                    : AppColors.brown.withValues(alpha: 0.5),
              ),
            ),
            if (isMine) ...[
              const SizedBox(width: 4),
              Icon(
                message.readBy.length > 1
                    ? Icons.done_all
                    : Icons.done,
                size:  12,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _buildImage(BuildContext context) {
    final url = message.attachments.firstOrNull?.url ?? '';
    return GestureDetector(
      onTap: () => onMediaTap?.call(url, true),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft:     const Radius.circular(14),
          topRight:    const Radius.circular(14),
          bottomLeft:  Radius.circular(isMine ? 14 : 4),
          bottomRight: Radius.circular(isMine ? 4 : 14),
        ),
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: url,
              width:    220, height: 160,
              fit:      BoxFit.cover,
              placeholder: (_, __) => Container(
                width: 220, height: 160,
                color: AppColors.creamDark,
                child: const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.burgundy)),
              ),
              errorWidget: (_, __, ___) => Container(
                width: 220, height: 160,
                color: AppColors.creamDark,
                child: const Icon(Icons.broken_image,
                    color: AppColors.brown),
              ),
            ),
            Positioned(
              bottom: 6, right: 8,
              child: Text(
                message.timestamp.fullTime,
                style: const TextStyle(
                    fontSize: 10, color: Colors.white,
                    shadows: [Shadow(
                        color: Colors.black45,
                        blurRadius: 4)]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFile() {
    final att = message.attachments.firstOrNull;
    return GestureDetector(
      onTap: () =>
          onMediaTap?.call(att?.url ?? '', false),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: isMine
                    ? Colors.white.withValues(alpha: 0.2)
                    : AppColors.cream,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.insert_drive_file_outlined,
                  color: isMine ? Colors.white : AppColors.burgundy,
                  size: 20),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    att?.name ?? 'File',
                    style: TextStyle(
                      color: isMine ? Colors.white : AppColors.darkSurface,
                      fontSize:   13,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (att?.formattedSize.isNotEmpty == true)
                    Text(
                      att!.formattedSize,
                      style: TextStyle(
                        color: isMine
                            ? Colors.white.withValues(alpha: 0.6)
                            : AppColors.brown.withValues(alpha: 0.6),
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}