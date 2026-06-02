import 'package:cloud_firestore/cloud_firestore.dart';

class LastMessageInfo {
  final String text;
  final String senderId;
  final Timestamp timestamp;

  const LastMessageInfo({
    required this.text,
    required this.senderId,
    required this.timestamp,
  });

  factory LastMessageInfo.fromMap(Map<String, dynamic> m) => LastMessageInfo(
    text:      m['text']      ?? '',
    senderId:  m['senderId']  ?? '',
    timestamp: m['timestamp'] ?? Timestamp.now(),
  );

  Map<String, dynamic> toMap() => {
    'text':      text,
    'senderId':  senderId,
    'timestamp': timestamp,
  };
}

class ConversationModel {
  final String id;
  final String type; // 'direct' | 'group'
  final String? name;
  final String? photoUrl;
  final List<String> members;
  final List<String> admins;
  final LastMessageInfo? lastMessage;
  final Timestamp lastActivity;
  final Map<String, int> unreadCount;

  const ConversationModel({
    required this.id,
    required this.type,
    this.name,
    this.photoUrl,
    required this.members,
    required this.admins,
    this.lastMessage,
    required this.lastActivity,
    this.unreadCount = const {},
  });

  bool get isGroup  => type == 'group';
  bool get isDirect => type == 'direct';

  int unreadFor(String uid) => unreadCount[uid] ?? 0;

  factory ConversationModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;

// Sécurité pour le timestamp Firebase qui peut être nul ou en cours de calcul
  Timestamp activityTimestamp;
  if (d['lastActivity'] is Timestamp) {
    activityTimestamp = d['lastActivity'] as Timestamp;
  } else {
    activityTimestamp = Timestamp.now(); // Valeur de secours si Firebase n'a pas fini son calcul
  }

    return ConversationModel(
      id:           doc.id,
      type:         d['type']     ?? 'direct',
      name:         d['name'],
      photoUrl:     d['photoUrl'],
      members:      List<String>.from(d['members']  ?? []),
      admins:       List<String>.from(d['admins']   ?? []),
      lastMessage:  d['lastMessage'] != null
          ? LastMessageInfo.fromMap(
              d['lastMessage'] as Map<String, dynamic>)
          : null,
          // On utilise notre variable ultra-sécurisée ici
    lastActivity: activityTimestamp, 
    
    unreadCount:  Map<String, int>.from(
      (d['unreadCount'] as Map? ?? {}).map(
        (k, v) => MapEntry(k.toString(), (v as num).toInt()))),
  );
}

  Map<String, dynamic> toMap() => {
    'type':         type,
    'name':         name,
    'photoUrl':     photoUrl,
    'members':      members,
    'admins':       admins,
    'lastMessage':  lastMessage?.toMap(),
    'lastActivity': lastActivity,
    'unreadCount':  unreadCount,
  };
}