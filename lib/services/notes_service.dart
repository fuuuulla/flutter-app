import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants.dart';
import '../models/note_model.dart';

class NotesService {
  NotesService._();
  static final NotesService instance = NotesService._();

  final _db = FirebaseFirestore.instance;

  Stream<List<NoteModel>> notesStream(String convId) =>
      _db.collection(AppConstants.notesCol)
          .where('conversationId', isEqualTo: convId)
          .orderBy('isPinned', descending: true)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((s) => s.docs.map(NoteModel.fromFirestore).toList());

  Future<NoteModel?> getNote(String noteId) async {
    final doc = await _db
        .collection(AppConstants.notesCol)
        .doc(noteId)
        .get();
    return doc.exists ? NoteModel.fromFirestore(doc) : null;
  }

  Future<String> createNote({
    required String conversationId,
    required String authorId,
    required String authorName,
    required String title,
    required String content,
    List<String> tags = const [],
    bool notifyMembers = false,
  }) async {
    final ref = await _db.collection(AppConstants.notesCol).add({
      'conversationId': conversationId,
      'authorId':       authorId,
      'authorName':     authorName,
      'title':          title,
      'content':        content,
      'tags':           tags,
      'isPinned':       false,
      'notifyMembers':  notifyMembers,
      'createdAt':      FieldValue.serverTimestamp(),
      'updatedAt':      FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> updateNote(
    String noteId, {
    String? title,
    String? content,
    List<String>? tags,
  }) async {
    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (title   != null) updates['title']   = title;
    if (content != null) updates['content'] = content;
    if (tags    != null) updates['tags']    = tags;
    await _db.collection(AppConstants.notesCol)
        .doc(noteId)
        .update(updates);
  }

  Future<void> togglePin(String noteId, bool pin) =>
      _db.collection(AppConstants.notesCol)
          .doc(noteId)
          .update({'isPinned': pin});

  Future<void> deleteNote(String noteId) =>
      _db.collection(AppConstants.notesCol).doc(noteId).delete();
}