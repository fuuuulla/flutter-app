import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../services/chat_service.dart';
import 'auth_provider.dart';

// All conversations for current user
final conversationsProvider =
    StreamProvider<List<ConversationModel>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid.isEmpty) return Stream.value([]);
  return ChatService.instance.conversationsStream(uid);
});

// Filtered conversations
final filteredConversationsProvider =
    Provider.family<List<ConversationModel>, String>((ref, filter) {
  final all = ref.watch(conversationsProvider).asData?.value ?? [];
  if (filter == 'groups') return all.where((c) => c.isGroup).toList();
  if (filter == 'direct') return all.where((c) => c.isDirect).toList();
  return all;
});

// Messages for a specific conversation
final messagesProvider =
    StreamProvider.family<List<MessageModel>, String>((ref, convId) {
  if (convId.isEmpty) return Stream.value([]);
  return ChatService.instance.messagesStream(convId);
});

// Chat service instance
final chatServiceProvider = Provider<ChatService>((ref) =>
    ChatService.instance);