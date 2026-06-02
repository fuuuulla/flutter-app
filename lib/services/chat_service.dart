import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../models/attachment_model.dart';

class ChatService {
  ChatService._();
  static final ChatService instance = ChatService._();

  final _db = FirebaseFirestore.instance;

  // ─── Conversations ────────────────────────────────────────

  Stream<List<ConversationModel>> conversationsStream(String uid) =>
      _db
          .collection(AppConstants.conversationsCol)
          .where('members', arrayContains: uid)
          .orderBy('lastActivity', descending: true)
          .snapshots()
          .map((s) =>
              s.docs.map(ConversationModel.fromFirestore).toList());

  Future<ConversationModel?> getConversation(String convId) async {
    final doc = await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .get();
    return doc.exists ? ConversationModel.fromFirestore(doc) : null;
  }

  Future<String> createDirectConversation({
    required String myUid,
    required String otherUid,
  }) async {
    // Vérifie si existe déjà
    final existing = await _db
        .collection(AppConstants.conversationsCol)
        .where('type', isEqualTo: AppConstants.typeDirect)
        .where('members', arrayContains: myUid)
        .get();

    for (final doc in existing.docs) {
      final members = List<String>.from(doc['members'] ?? []);
      if (members.contains(otherUid)) return doc.id;
    }

    // Crée nouvelle conversation
    final ref = await _db
        .collection(AppConstants.conversationsCol)
        .add({
      'type':         AppConstants.typeDirect,
      'name':         null,
      'photoUrl':     null,
      'members':      [myUid, otherUid],
      'admins':       [myUid],
      'lastMessage':  {},
      'lastActivity': FieldValue.serverTimestamp(),
      'unreadCount':  {myUid: 0, otherUid: 0},
    });
    return ref.id;
  }

  Future<String> createGroupConversation({
  required String groupName,
  required String creatorUid,
}) async {
  final List<String> members = [creatorUid];

  final Map<String, int> unreadCount = {
    creatorUid: 0,
  };

  final now = DateTime.now();

  // On prépare une structure de type Map pour lastMessage
  final Map<String, dynamic> initialMessage = {
    'content': 'Groupe créé',
    'senderId': creatorUid,
    'senderName': '', // Tu pourras mettre le nom du créateur si besoin
    'sentAt': Timestamp.fromDate(now),
    'type': 'text',
  };

  final docRef = await _db.collection('conversations').add({
    'name': groupName,
    'type': 'group',
    'members': members,
    'unreadCount': unreadCount,
    'lastMessage': initialMessage, // <-- On envoie la Map ici, plus un simple String !
    'lastSenderId': creatorUid,
    'lastActivity': Timestamp.fromDate(now), 
    'createdAt': Timestamp.fromDate(now),
  });

  return docRef.id;
}

  Future<void> addUserToGroup({
  required String conversationId,
  required String userUid,
}) async {
  await _db.collection('conversations').doc(conversationId).update({
    //FieldValue.arrayUnion ajoute l'ID au tableau sans faire de doublons
    'members': FieldValue.arrayUnion([userUid]),
    // On initialise le compteur de messages non lus pour ce nouvel utilisateur
    'unreadCount.$userUid': 0, 
  });
}

  Future<void> removeMemberFromGroup(
      String convId, String uid) async {
    await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .update({
      'members': FieldValue.arrayRemove([uid]),
    });
  }

  Future<void> deleteConversation(String convId) async {
    // Supprime tous les messages d'abord
    final msgs = await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .collection(AppConstants.messagesCol)
        .get();
    final batch = _db.batch();
    for (final doc in msgs.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_db
        .collection(AppConstants.conversationsCol)
        .doc(convId));
    await batch.commit();
  }

  // ─── Messages ─────────────────────────────────────────────

  Stream<List<MessageModel>> messagesStream(String convId) =>
      _db
          .collection(AppConstants.conversationsCol)
          .doc(convId)
          .collection(AppConstants.messagesCol)
          .orderBy('timestamp', descending: false)
          .limitToLast(AppConstants.messagesPageSize)
          .snapshots()
          .map((s) =>
              s.docs.map(MessageModel.fromFirestore).toList());

  Future<void> sendMessage({
    required String convId,
    required String senderId,
    required String senderName,
    required String content,
    MessageType type = MessageType.text,
    List<AttachmentModel> attachments = const [],
    String? noteId,
    String? noteTitle,
  }) async {
    // ✅ Fix — sauvegarde correcte dans Firestore
    final msgData = {
      'conversationId': convId,
      'senderId':       senderId,
      'senderName':     senderName,
      'content':        content,
      'type':           type.name,
      'attachments':
          attachments.map((a) => a.toMap()).toList(),
      'noteId':         noteId,
      'noteTitle':      noteTitle,
      'timestamp':      FieldValue.serverTimestamp(),
      'readBy':         [senderId],
    };

    await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .collection(AppConstants.messagesCol)
        .add(msgData);

    // Met à jour lastMessage
    final convDoc = await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .get();
    final members =
        List<String>.from(convDoc['members'] ?? []);

    final updates = <String, dynamic>{
      'lastMessage': {
        'text':      _previewText(content, type),
        'senderId':  senderId,
        'timestamp': FieldValue.serverTimestamp(),
      },
      'lastActivity': FieldValue.serverTimestamp(),
    };

    for (final uid in members) {
      if (uid != senderId) {
        updates['unreadCount.$uid'] =
            FieldValue.increment(1);
      }
    }

    await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .update(updates);
  }

  // ✅ Modifier un message
  Future<void> editMessage(
      String convId, String msgId, String newContent) async {
    await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .collection(AppConstants.messagesCol)
        .doc(msgId)
        .update({
      'content':  newContent,
      'edited':   true,
      'editedAt': FieldValue.serverTimestamp(),
    });
  }

  // ✅ Supprimer un message
  Future<void> deleteMessage(
      String convId, String msgId) async {
    await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .collection(AppConstants.messagesCol)
        .doc(msgId)
        .update({
      'content': 'Message supprimé',
      'deleted': true,
    });
  }

  Future<void> markAsRead(
      String convId, String uid) async {
    await _db
        .collection(AppConstants.conversationsCol)
        .doc(convId)
        .update({'unreadCount.$uid': 0});
  }

  String _previewText(String content, MessageType type) {
    switch (type) {
      case MessageType.image:
        return '📷 Photo';
      case MessageType.file:
        return '📎 Fichier';
      case MessageType.note:
        return '📝 Note: $content';
      default:
        return content;
    }
  }
}