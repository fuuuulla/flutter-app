import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

// Single user by uid
final userByIdProvider =
    StreamProvider.family<UserModel?, String>((ref, uid) {
  if (uid.isEmpty) return Stream.value(null);
  return UserService.instance.userStream(uid);
});

// Search state
final userSearchQueryProvider = StateProvider<String>((ref) => '');

final userSearchResultsProvider =
    FutureProvider.family<List<UserModel>, String>((ref, query) {
  if (query.trim().isEmpty) return Future.value([]);
  return UserService.instance.searchUsers(query);
});

// User service instance
final userServiceProvider = Provider<UserService>((ref) =>
    UserService.instance);