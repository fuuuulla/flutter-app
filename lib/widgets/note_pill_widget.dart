import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class NotePillWidget extends StatelessWidget {
  final String noteTitle;
  final String noteId;
  final VoidCallback? onTap;

  const NotePillWidget({
    required this.noteTitle,
    required this.noteId,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.goldLight.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sticky_note_2_outlined,
                color: AppColors.brown, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Note',
                      style: TextStyle(
                          fontSize: 10,
                          color: AppColors.brown,
                          fontWeight: FontWeight.w500)),
                  Text(
                    noteTitle,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.burgundyDark,
                        fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right,
                color: AppColors.brown, size: 16),
          ],
        ),
      ),
    );
  }
}