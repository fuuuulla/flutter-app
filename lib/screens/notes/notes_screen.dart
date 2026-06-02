import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';
import '../../providers/notes_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/notes_service.dart';
import '../../widgets/note_card_widget.dart';

class NotesScreen extends ConsumerWidget {
  final String conversationId;
  final String conversationName;

  const NotesScreen({
    required this.conversationId,
    required this.conversationName,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider(conversationId));
    final currentUid = ref.watch(currentUidProvider);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.brown,
                AppColors.brownLight,
              ],
              begin: Alignment.topLeft,
              end:   Alignment.bottomRight,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notes',
                style: TextStyle(
                    color: Colors.white, fontSize: 16)),
            Text(conversationName,
                style: TextStyle(
                    color:    Colors.white.withValues(alpha: 0.7),
                    fontSize: 12)),
          ],
        ),
      ),
      backgroundColor: AppColors.cream,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(
          '/chat/$conversationId/notes/editor'
          '?name=${Uri.encodeComponent(conversationName)}',
        ),
        tooltip: 'New note',
        child:   const Icon(Icons.add),
      ),
      body: notesAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(
                color: AppColors.burgundy)),
        error: (e, _) =>
            Center(child: Text('Error: $e')),
        data: (notes) {
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sticky_note_2_outlined,
                      size:  64,
                      color: AppColors.brown.withValues(alpha: 0.3)),
                  const SizedBox(height: 12),
                  Text('No notes yet',
                      style: TextStyle(
                          color:    AppColors.brown.withValues(alpha: 0.5),
                          fontSize: 18)),
                  const SizedBox(height: 6),
                  Text('Tap + to create the first note',
                      style: TextStyle(
                          color:    AppColors.brown.withValues(alpha: 0.4),
                          fontSize: 13)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding:   const EdgeInsets.all(12),
            itemCount: notes.length,
            itemBuilder: (_, i) {
              final note = notes[i];
              return NoteCardWidget(
                note: note,
                onTap: () => context.push(
                  '/chat/$conversationId/notes/editor'
                  '?noteId=${note.id}'
                  '&name=${Uri.encodeComponent(conversationName)}',
                ),
                onPin: () => NotesService.instance
                    .togglePin(note.id, !note.isPinned),
                onDelete: note.authorId == currentUid
                    ? () async {
                        final confirm =
                            await _confirmDelete(context);
                        if (confirm == true) {
                          await NotesService.instance
                              .deleteNote(note.id);
                        }
                      }
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) =>
      showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title:   const Text('Delete note?'),
          content: const Text(
              'This note will be permanently deleted.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete',
                    style: TextStyle(color: Colors.red))),
          ],
        ),
      );
}