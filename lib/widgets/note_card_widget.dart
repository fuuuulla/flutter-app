import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/extensions.dart';
import '../models/note_model.dart';

class NoteCardWidget extends StatelessWidget {
  final NoteModel     note;
  final VoidCallback  onTap;
  final VoidCallback? onPin;
  final VoidCallback? onDelete;

  const NoteCardWidget({
    required this.note,
    required this.onTap,
    this.onPin,
    this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(
              color: note.isPinned ? AppColors.gold : AppColors.burgundy,
              width: 4,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset:     const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: const TextStyle(
                      fontSize:   15,
                      fontWeight: FontWeight.w600,
                      color:      AppColors.burgundyDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (note.isPinned)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.push_pin,
                        color: AppColors.gold, size: 16),
                  ),
                if (onPin != null)
                  InkWell(
                    onTap: onPin,
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        note.isPinned
                            ? Icons.push_pin
                            : Icons.push_pin_outlined,
                        color: AppColors.brown.withValues(alpha: 0.5),
                        size: 16,
                      ),
                    ),
                  ),
                if (onDelete != null)
                  InkWell(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.delete_outline,
                          color: Colors.red.withValues(alpha: 0.6), size: 16),
                    ),
                  ),
              ]),

              const SizedBox(height: 6),

              // Content preview
              Text(
                note.content,
                style: TextStyle(
                    fontSize: 13,
                    color:    AppColors.brown.withValues(alpha: 0.7),
                    height:   1.5),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Footer: date + tags
              Row(children: [
                Text(
                  note.updatedAt.dateLabel,
                  style: TextStyle(
                      fontSize: 11,
                      color: AppColors.brown.withValues(alpha: 0.5)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: note.tags
                        .take(3)
                        .map((t) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color:        AppColors.cream,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: AppColors.creamDark),
                              ),
                              child: Text(t,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      color:    AppColors.brown)),
                            ))
                        .toList(),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}