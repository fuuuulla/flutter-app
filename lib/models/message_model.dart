import 'package:cloud_firestore/cloud_firestore.dart';
import 'attachment_model.dart';

// Ce fichier définit la structure de données d'un message dans l'application.
enum MessageType { text, image, file, note }

class MessageModel {
  
  final String id;             // ID unique du message(généré par Firestore)

  final String conversationId; // ID de la discussion à laquelle appartient le message

  final String senderId;       // ID de l'utilisateur qui a envoyé le message

  final String senderName;     // Pseudo de l'expéditeur au moment de l'envoi

  final String content;        
  final MessageType type;      // Type du message (text, image, file, ou note)

  final List<AttachmentModel> attachments; // Liste de fichiers joints (images, pdf...)

  final String? noteId;        // ID de la note associée (optionnel, si type == note)

  final String? noteTitle;     // Titre de la note associée (optionnel)
  final Timestamp timestamp;   // Date et heure précises de l'envoi
  final List<String> readBy;   // Liste des UIDs des utilisateurs qui ont lu ce message

  // methode this : affiche les valeurs des variables déclarées en temps reel
  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.type,
    required this.timestamp,
    this.attachments = const [], // Par défaut : liste vide
    this.noteId,
    this.noteTitle,
    this.readBy = const [],      // Par défaut : personne n'a lu
  });

  // ===========================================================================
  // 4. LES GETTERS = recuperateur (Raccourcis pour simplifier l'affichage dans l'UI)
  // ===========================================================================
  bool get isText  => type == MessageType.text;
  bool get isImage => type == MessageType.image;
  bool get isFile  => type == MessageType.file;
  bool get isNote  => type == MessageType.note;

  // ===========================================================================
  // 5. DESERIALISATION (Firestore Map ➔ Objet Dart)
  // ===========================================================================
  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return MessageModel(
      id:             doc.id,
      conversationId: d['conversationId'] ?? '',
      senderId:       d['senderId']       ?? '',
      senderName:     d['senderName']     ?? '',
      content:        d['content']        ?? '',
      
      // Convertit le texte brut de Firestore (ex: "image") en valeur Enum (MessageType.image)
      type: MessageType.values.firstWhere(
        (e) => e.name == (d['type'] ?? 'text'),
        orElse: () => MessageType.text, // Sécurité si le type est inconnu
      ),
      
      // Convertit la liste de Maps brutes en une vraie liste d'objets 'AttachmentModel'
      attachments: ((d['attachments'] as List?) ?? [])
          .map((a) => AttachmentModel.fromMap(a as Map<String, dynamic>))
          .toList(),
          
      noteId:    d['noteId'],
      noteTitle: d['noteTitle'],
      timestamp: d['timestamp'] ?? Timestamp.now(),
      readBy:    List<String>.from(d['readBy'] ?? []),
    );
  }

  // ===========================================================================
  // 6. SERIALISATION (Objet Dart ➔ Firestore Map)
  // ===========================================================================
  Map<String, dynamic> toMap() => {
    'conversationId': conversationId,
    'senderId':       senderId,
    'senderName':     senderName,
    'content':        content,
    'type':           type.name, // Enregistre le nom textuel de l'enum (ex: "text")
    
    // Convertit chaque objet pièce jointe en Map pour Firestore
    'attachments':    attachments.map((a) => a.toMap()).toList(),
    
    'noteId':         noteId,
    'noteTitle':      noteTitle,
    
    // Demande au serveur Firebase de mettre sa propre heure exacte (évite les tricheries de l'heure du téléphone)
    'timestamp':      FieldValue.serverTimestamp(),
    'readBy':         readBy,
  };
}