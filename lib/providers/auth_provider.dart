import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

// Firebase auth state
final authStateProvider = StreamProvider<User?>((ref) =>
    AuthService.instance.authState);

// Current user's Firestore doc
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) => user != null
        ? UserService.instance.userStream(user.uid)
        : Stream.value(null),
    loading: () => Stream.value(null),
    error:   (_, __) => Stream.value(null),
  );
});

// Current UID convenience
final currentUidProvider = Provider<String>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  return user?.uid ?? '';
});

// Auth service instance
final authServiceProvider = Provider<AuthService>((ref) =>
    AuthService.instance);