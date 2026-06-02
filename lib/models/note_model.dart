import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String conversationId;
  final String authorId;
  final String authorName;
  final String title;
  final String content;
  final List<String> tags;
  final bool isPinned;
  final bool notifyMembers;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  const NoteModel({
    required this.id,
    required this.conversationId,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.content,
    this.tags = const [],
    this.isPinned = false,
    this.notifyMembers = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return NoteModel(
      id:             doc.id,
      conversationId: d['conversationId'] ?? '',
      authorId:       d['authorId']       ?? '',
      authorName:     d['authorName']     ?? '',
      title:          d['title']          ?? '',
      content:        d['content']        ?? '',
      tags:           List<String>.from(d['tags']   ?? []),
      isPinned:       d['isPinned']       ?? false,
      notifyMembers:  d['notifyMembers']  ?? false,
      createdAt:      d['createdAt']      ?? Timestamp.now(),
      updatedAt:      d['updatedAt']      ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'conversationId': conversationId,
    'authorId':       authorId,
    'authorName':     authorName,
    'title':          title,
    'content':        content,
    'tags':           tags,
    'isPinned':       isPinned,
    'notifyMembers':  notifyMembers,
    'createdAt':      FieldValue.serverTimestamp(),
    'updatedAt':      FieldValue.serverTimestamp(),
  };

  NoteModel copyWith({String? title, String? content, List<String>? tags, bool? isPinned}) =>
      NoteModel(
        id: id, conversationId: conversationId,
        authorId: authorId, authorName: authorName,
        title:   title   ?? this.title,
        content: content ?? this.content,
        tags:    tags    ?? this.tags,
        isPinned: isPinned ?? this.isPinned,
        notifyMembers: notifyMembers,
        createdAt: createdAt, updatedAt: Timestamp.now(),
      );
}