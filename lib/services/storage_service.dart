import 'dart:io'; // manipules les fichier (upload mobile)
import 'dart:convert'; // encoder et décoder JSON
import 'package:flutter/foundation.dart'; // détecter Web ou Mobile
import 'package:http/http.dart' as http; // faire des requetes HTTP
import 'package:http_parser/http_parser.dart'; // analyser type contenu HTTP
import 'package:image_picker/image_picker.dart'; // choisir image galerie/camera
import 'package:file_picker/file_picker.dart'; // choisir fichier(pdf...)
import 'package:mime/mime.dart'; // gérer les types MIME
import 'package:path/path.dart' as p; // travailler avec chemins fichiers
import 'package:uuid/uuid.dart'; // générer IDs uniques
import '../core/cloudinary_config.dart';
import '../models/attachment_model.dart';


class StorageService { // permet upload images/fichiers vers Cloudinary

  StorageService._(); // constructeur privé

  static final StorageService instance =
      StorageService._(); // une seule copie dans toute l'app

  final _picker = ImagePicker(); // ouvrir galerie/camera

  final _uuid = const Uuid(); // créer IDs uniques

  // ─── upload image depuis galerie ─────────────────────────────

  Future<AttachmentModel?> pickAndUploadImage(
      String convId) async {

    try {

      final picked = await _picker.pickImage(

        source:       ImageSource.gallery,

        imageQuality: 75,

        maxWidth:     1920,
      );

      // user annule sélection
      if (picked == null) return null;

      // WEB ne supporte pas File(path)
      if (kIsWeb) {

        // lire image en bytes
        final bytes = await picked.readAsBytes();

        return _uploadBytesToCloudinary(

          bytes: bytes,

          fileName: picked.name,

          folder: 'chats/$convId/images',

          type: 'image',

          mimeType: 'image/jpeg',
        );

      } else {

        // MOBILE utilise File(path)
        return _uploadFile(

          file: File(picked.path),

          folder: 'chats/$convId/images',

          type: 'image',
        );
      }

    } catch (e) {

      if (kDebugMode) {
        print('Image upload error: $e');
      }

      return null;
    }
  }

  // ─── upload fichier quelconque ───────────────────────────────

  Future<AttachmentModel?> pickAndUploadFile( // pdf, docx, xls, etc
      String convId) async { 

    try {

      final result = await FilePicker.platform.pickFiles( //explorer fichiers from smartphone

        allowMultiple: false, // un seul fichier

        withData: kIsWeb, // WEB a besoin des bytes
      );

      // user annule
      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = result.files.single;

      // WEB
      if (kIsWeb) {

        if (file.bytes == null) return null;

        return _uploadBytesToCloudinary(

          bytes: file.bytes!,

          fileName: file.name,

          folder: 'chats/$convId/files',

          type: 'file',

          mimeType:
              lookupMimeType(file.name)
              ?? 'application/octet-stream',
        );

      } else {

        // MOBILE
        if (file.path == null) return null;

        return _uploadFile(

          file: File(file.path!),

          folder: 'chats/$convId/files',

          type: 'file',

          fileName: file.name,
        );
      }

    } catch (e) {

      if (kDebugMode) {
        print('File upload error: $e');
      }

      return null;
    }
  }

  // ─── upload avatar user ──────────────────────────────────────

  Future<AttachmentModel?> pickAndUploadAvatar(
      String userId) async {

    final picked = await _picker.pickImage(

      source:       ImageSource.gallery,

      imageQuality: 85,

      maxWidth:     400,
    );

    if (picked == null) return null;

    // WEB
    if (kIsWeb) {

      final bytes = await picked.readAsBytes();

      return _uploadBytesToCloudinary(

        bytes: bytes,

        fileName: picked.name,

        folder: 'avatars/$userId',

        type: 'image',

        mimeType: 'image/jpeg',
      );

    } else {

      // MOBILE
      return _uploadFile(

        file: File(picked.path),

        folder: 'avatars/$userId',

        type: 'image',
      );
    }
  }

  // ─── Upload avatar depuis File direct ────────────────────────

  Future<AttachmentModel> uploadAvatarFromFile(
      String userId,
      File file,
      ) async {

    return _uploadFile(

      file: file,

      folder: 'avatars/$userId',

      type: 'image',
    );
  }

  // ─── Upload bytes vers Cloudinary (WEB) ──────────────────────

  Future<AttachmentModel> _uploadBytesToCloudinary({

    required Uint8List bytes,

    required String fileName,

    required String folder,

    required String type,

    required String mimeType,

  }) async {

    final publicId = _uuid.v4(); // id unique

    final isImage = type == 'image';

    // choisir URL upload selon type
    final url = isImage
        ? CloudinaryConfig.imageUploadUrl
        : CloudinaryConfig.fileUploadUrl;

    final request = http.MultipartRequest(

      'POST',

      Uri.parse(url),
    );

    // config Cloudinary
    request.fields['upload_preset'] =
        CloudinaryConfig.uploadPreset;

    request.fields['folder'] = folder;

    request.fields['public_id'] = publicId;

    // ajouter bytes dans requete HTTP
    request.files.add(

      http.MultipartFile.fromBytes(

        'file',

        bytes,

        filename: fileName,

        contentType:
            MediaType.parse(mimeType),
      ),
    );

    // envoyer vers Cloudinary
    final streamed = await request.send();

    final response =
        await http.Response.fromStream(streamed);

    // upload failed
    if (response.statusCode != 200) {

      throw Exception(
          'Cloudinary error: ${response.body}');
    }

    // décoder réponse JSON
    final data =
        jsonDecode(response.body)
        as Map<String, dynamic>;

    // retourner infos fichier/image
    return AttachmentModel(

      url:
          data['secure_url'] as String,

      publicId:
          data['public_id'] as String,

      name: fileName,

      type: type,

      sizeBytes: bytes.length,

      mimeType: mimeType,
    );
  }

  // ─── Upload fichier/image MOBILE ─────────────────────────────

  Future<AttachmentModel> _uploadFile({

    required File file,

    required String folder,

    required String type,

    String? fileName,

  }) async {

    final name =
        fileName ?? p.basename(file.path);

    // détecter type MIME automatiquement
    final mimeType =
        lookupMimeType(file.path)
        ?? 'application/octet-stream';

    final publicId = _uuid.v4(); // id unique

    final isImage = type == 'image';

    // choisir URL upload
    final url = isImage
        ? CloudinaryConfig.imageUploadUrl
        : CloudinaryConfig.fileUploadUrl;

    final request = http.MultipartRequest(

      'POST',

      Uri.parse(url),
    );

    // config Cloudinary
    request.fields['upload_preset'] =
        CloudinaryConfig.uploadPreset;

    request.fields['folder'] = folder;

    request.fields['public_id'] = publicId;

    // ajouter fichier dans requete HTTP
    request.files.add(

      await http.MultipartFile.fromPath(

        'file',

        file.path,

        contentType:
            MediaType.parse(mimeType),
      ),
    );

    // envoyer vers Cloudinary
    final streamed = await request.send();

    final response =
        await http.Response.fromStream(streamed);

    // upload failed
    if (response.statusCode != 200) {

      throw Exception(
          'Cloudinary error: ${response.body}');
    }

    // Cloudinary retourne JSON
    final data =
        jsonDecode(response.body)
        as Map<String, dynamic>;

    final fileSize =
        await file.length();

    // construire objet attachment
    return AttachmentModel(

      url:
          data['secure_url'] as String,

      publicId:
          data['public_id'] as String,

      name: name,

      type: type,

      sizeBytes: fileSize,

      mimeType: mimeType,
    );
  }

  // ─── Supprimer image/fichier (optionnel) ─────────────────────

  // Cloudinary ne permet pas suppression directe
  // depuis frontend pour raisons sécurité

  // nécessite backend ou Cloud Function

  Future<void> deleteFile(
      String publicId) async {

    // À implémenter plus tard
  }
}