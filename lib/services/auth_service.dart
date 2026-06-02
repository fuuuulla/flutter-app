import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart'; // ✅ pour kIsWeb
import '../core/constants.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth    _auth   = FirebaseAuth.instance;
  final FirebaseFirestore _db   = FirebaseFirestore.instance;
  final GoogleSignIn    _google = GoogleSignIn();

  User?  get currentUser => _auth.currentUser;
  String get currentUid  => _auth.currentUser!.uid;
  Stream<User?> get authState => _auth.authStateChanges();

  Future<UserCredential> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await cred.user!.updateDisplayName(displayName);
    await _createUserDoc(
      uid:         cred.user!.uid,
      displayName: displayName,
      email:       email,
      photoUrl:    null,
    );
    return cred;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    await _setOnline(cred.user!.uid, true);
    return cred;
  }

  Future<UserCredential> signInWithGoogle() async {
  if (kIsWeb) {
    // ✅ Google Sign-In pour Web
    final provider = GoogleAuthProvider();
    provider.addScope('email');
    provider.addScope('profile');
    final result = await _auth.signInWithPopup(provider);
    final isNew = result.additionalUserInfo?.isNewUser ?? false;
    if (isNew) {
      await _createUserDoc(
        uid:         result.user!.uid,
        displayName: result.user!.displayName ?? 'User',
        email:       result.user!.email ?? '',
        photoUrl:    result.user!.photoURL,
      );
    } else {
      await _setOnline(result.user!.uid, true);
    }
    return result;
  }

  // Mobile
  final googleUser = await _google.signIn();
  if (googleUser == null) throw Exception('Google sign-in cancelled');
  final googleAuth = await googleUser.authentication;
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken:     googleAuth.idToken,
  );
  final result = await _auth.signInWithCredential(credential);
  final isNew  = result.additionalUserInfo?.isNewUser ?? false;
  if (isNew) {
    await _createUserDoc(
      uid:         result.user!.uid,
      displayName: result.user!.displayName ?? 'User',
      email:       result.user!.email ?? '',
      photoUrl:    result.user!.photoURL,
    );
  } else {
    await _setOnline(result.user!.uid, true);
  }
  return result;
}

  Future<void> logout() async {
    if (currentUser != null) {
      await _setOnline(currentUser!.uid, false);
    }
    await _google.signOut();
    await _auth.signOut();
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> updateDisplayName(String name) async {
    await currentUser!.updateDisplayName(name);
    await _db
        .collection(AppConstants.usersCol)
        .doc(currentUser!.uid)
        .update({'displayName': name});
  }

  Future<void> updateFcmToken(String token) async {
    if (currentUser == null) return;
    await _db
        .collection(AppConstants.usersCol)
        .doc(currentUser!.uid)
        .update({'fcmToken': token});
  }

  Future<void> _createUserDoc({
    required String uid,
    required String displayName,
    required String email,
    String? photoUrl,
  }) async {
    await _db.collection(AppConstants.usersCol).doc(uid).set({
      'uid':         uid,
      'displayName': displayName,
      'email':       email,
      'photoUrl':    photoUrl,
      'fcmToken':    '',
      'isOnline':    true,
      'lastSeen':    FieldValue.serverTimestamp(),
      'createdAt':   FieldValue.serverTimestamp(),
    });
  }

  Future<void> _setOnline(String uid, bool online) async {
    await _db
        .collection(AppConstants.usersCol)
        .doc(uid)
        .update({
      'isOnline': online,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }
}