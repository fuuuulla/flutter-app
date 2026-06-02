import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class ChatInputBar extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback  onSend;
  final VoidCallback  onImagePick;
  final VoidCallback  onFilePick;
  final VoidCallback  onNoteAdd;
  final bool isLoading;

  const ChatInputBar({
    required this.controller,
    required this.onSend,
    required this.onImagePick,
    required this.onFilePick,
    required this.onNoteAdd,
    this.isLoading = false,
    super.key,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() {
      final has = widget.controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
            top: BorderSide(color: AppColors.creamDark)),
      ),
      child: SafeArea(
        top: false,
        child: Row(children: [
          // Attachment buttons
          _IconBtn(
              icon:    Icons.image_outlined,
              onTap:   widget.onImagePick,
              tooltip: 'Send image'),
          _IconBtn(
              icon:    Icons.attach_file_rounded,
              onTap:   widget.onFilePick,
              tooltip: 'Send file'),
          _IconBtn(
              icon:    Icons.sticky_note_2_outlined,
              onTap:   widget.onNoteAdd,
              tooltip: 'Add note'),

          const SizedBox(width: 4),

          // Text field
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color:        AppColors.cream,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.creamDark),
              ),
              child: TextField(
                controller: widget.controller,
                maxLines:   null,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Write a message...',
                  hintStyle: TextStyle(
                      color: AppColors.brown.withValues(alpha: 0.5),
                      fontSize: 14),
                  border:
                      InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                ),
                onSubmitted: (_) {
                  if (_hasText) widget.onSend();
                },
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Send button
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: _hasText
                  ? AppColors.burgundy
                  : AppColors.creamDark,
              shape: BoxShape.circle,
            ),
            child: widget.isLoading
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2),
                  )
                : IconButton(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.send_rounded,
                      color: _hasText
                          ? Colors.white
                          : AppColors.brown.withValues(alpha: 0.4),
                      size: 20,
                    ),
                    onPressed: _hasText ? widget.onSend : null,
                  ),
          ),
        ]),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData   icon;
  final VoidCallback onTap;
  final String     tooltip;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap:         onTap,
      borderRadius:  BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon,
            color: AppColors.brown.withValues(alpha: 0.7),
            size:  22),
      ),
    ),
  );
}