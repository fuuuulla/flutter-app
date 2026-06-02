import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note_model.dart';
import '../services/notes_service.dart';

// Notes for a conversation
final notesProvider =
    StreamProvider.family<List<NoteModel>, String>((ref, convId) {
  if (convId.isEmpty) return Stream.value([]);
  return NotesService.instance.notesStream(convId);
});

// Notes service instance
final notesServiceProvider = Provider<NotesService>((ref) =>
    NotesService.instance);