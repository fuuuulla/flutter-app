import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
 
  final String uid;          // ID unique généré par Firebase Auth
  final String displayName;  
  final String email;        
  final String? photoUrl;    // URL de l'avatar stocké sur Cloudinary (peut être nul ?)
  final String fcmToken;     // Clé unique pour cibler cet appareil avec des notifications push
  final bool isOnline;      
  final Timestamp lastSeen;  
  final Timestamp createdAt; 

  
  // Le mot-clé 'this' fait référence aux variables déclarées juste ce temps-là.
  // 'const' optimise les performances mémoire de Flutter.
  const UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.fcmToken = '',       
    this.isOnline = false,    
    required this.lastSeen,
    required this.createdAt,
  });

  // ===========================================================================
  // 3. LES TRADUCTEURS (Désérialisation : JSON/Map ➔ Objet Dart)
  // ===========================================================================
  
  //le pont entre les données récupérées dans Firebase et leur utilisation dans votre app.
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid:         d['uid']         ?? doc.id,    // Si 'uid' est absent, prend l'ID du document
      displayName: d['displayName'] ?? '',        // Les '??' gèrent la sécurité en cas de valeur nulle
      email:       d['email']       ?? '',
      photoUrl:    d['photoUrl'],
      fcmToken:    d['fcmToken']    ?? '',
      isOnline:    d['isOnline']    ?? false,
      lastSeen:    d['lastSeen']    ?? Timestamp.now(),
      createdAt:   d['createdAt']   ?? Timestamp.now(),
    );
  }

  // Reçoit une simple Map de clés/valeurs utilisateur deja existe 
  factory UserModel.fromMap(Map<String, dynamic> d) => UserModel(
    uid:         d['uid']         ?? '',
    displayName: d['displayName'] ?? '',
    email:       d['email']       ?? '',
    photoUrl:    d['photoUrl'],
    fcmToken:    d['fcmToken']    ?? '',
    isOnline:    d['isOnline']    ?? false,
    lastSeen:    d['lastSeen']    ?? Timestamp.now(),
    createdAt:   d['createdAt']   ?? Timestamp.now(),
  );

  // ===========================================================================
  // 4. LE TRADUCTEUR INVERSE (Sérialisation : Objet Dart ➔ Map/JSON)
  // ===========================================================================
  
  // Transforme l'objet Flutter en paires clé/valeur textuelles pour que Firestore l'enregistre.
  Map<String, dynamic> toMap() => {
    'uid':         uid,
    'displayName': displayName,
    'email':       email,
    'photoUrl':    photoUrl,
    'fcmToken':    fcmToken,
    'isOnline':    isOnline,
    'lastSeen':    lastSeen,
    'createdAt':   createdAt,
  };

  // ===========================================================================
  // 5. LA DUPLICATION MODIFIÉE (L'immutabilité)
  // ===========================================================================
  
  // Comme nos variables sont 'final' (impossibles à modifier directement), 
  // cette méthode crée une copie de l'utilisateur en modifiant uniquement les champs voulus.
  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? fcmToken,
    bool?   isOnline,
  }) => UserModel(
    uid:         uid, // Reste inchangé psq unique
    displayName: displayName ?? this.displayName, // Nouveau pseudo OU l'actuel si non fourni
    email:       email, // Reste inchangé
    photoUrl:    photoUrl    ?? this.photoUrl,
    fcmToken:    fcmToken    ?? this.fcmToken,
    isOnline:    isOnline    ?? this.isOnline,
    lastSeen:    lastSeen,
    createdAt:   createdAt,
  );
}