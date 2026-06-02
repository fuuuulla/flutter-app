import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart'; 

class UserService {
  UserService._();
  static final UserService instance = UserService._();

  /// ✅ ÉCOUTE DU PROFIL EN TEMPS RÉEL (Sécurisée contre les valeurs nulles)
  Stream<UserModel?> userStream(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists || snapshot.data() == null) return null;
          final data = snapshot.data()!;
          
          return UserModel(
            uid:         data['uid'] ?? snapshot.id,
            email:       data['email'] ?? '',
            displayName: data['displayName'] ?? '',
            photoUrl:    data['photoUrl'],
            isOnline:    data['isOnline'] ?? false,
            lastSeen:    data['lastSeen'],
            createdAt:   data['createdAt'],
          );
        });
  }

  /// ✅ RECHERCHE D'UTILISATEURS (Sécurisée contre les valeurs nulles)
  Future<List<UserModel>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    try {
      final result = await FirebaseFirestore.instance
          .collection('users')
          .where('displayName', isGreaterThanOrEqualTo: query)
          .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
          .get();
          
      return result.docs.map((doc) {
        final data = doc.data();
        return UserModel(
          uid:         data['uid'] ?? doc.id,
          email:       data['email'] ?? '',
          displayName: data['displayName'] ?? '',
          photoUrl:    data['photoUrl'],
          isOnline:    data['isOnline'] ?? false,
          lastSeen:    data['lastSeen'],
          createdAt:   data['createdAt'],
        );
      }).toList();
    } catch (e) {
      print("SEARCH ERROR: $e");
      return [];
    }
  }

  /// Ancienne méthode pour Mobile
  Future<void> uploadAvatarFile(String uid, dynamic file) async {
    // Conservée intacte
  }

  /// ✅ ENVOI CLOUDINARY FONCTIONNEL POUR LE WEB
  Future<void> uploadAvatarBytes(String uid, Uint8List bytes) async {
    try {
      // ⚠️ Pense à mettre tes vrais identifiants Cloudinary ici :
      final String cloudName = "dgj5vk7ry"; 
      final String uploadPreset = "chatnotes_upload"; 

      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: 'avatar_$uid.jpg',
        ));

      final response = await request.send();
      
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonMap = jsonDecode(responseData);
        String downloadUrl = jsonMap['secure_url'];

        // Met à jour l'URL de l'image dans le profil de l'utilisateur
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'photoUrl': downloadUrl,
        });
      } else {
        throw Exception('Cloudinary upload failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to upload avatar to Cloudinary: $e');
    }
  }
}