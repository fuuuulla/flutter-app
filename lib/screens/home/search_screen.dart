import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/chat_service.dart';
import '../../widgets/avatar_widget.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl  = TextEditingController();
  String _query = '';
  bool   _loading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _startChat(UserModel user) async {
    final myUid = ref.read(currentUidProvider);
    setState(() => _loading = true);
    try {
      final convId = await ChatService.instance
          .createDirectConversation(myUid: myUid, otherUid: user.uid);
      if (mounted) {
        context.pop();
        context.push(
          '/chat/$convId?name=${Uri.encodeComponent(user.displayName)}&group=false',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(userSearchResultsProvider(_query));
    final currentUid   = ref.watch(currentUidProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus:  true,
          style:      const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText:  'Search people...',
            hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.6)),
            border:     InputBorder.none,
            filled:     false,
          ),
          onChanged: (v) =>
              setState(() => _query = v.trim()),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _ctrl.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.isEmpty
          ? Center(
              child: Text('Search for people to chat with',
                  style: TextStyle(
                      color: AppColors.brown.withValues(alpha: 0.5))))
          : resultsAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.burgundy)),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (users) {
                final filtered = users
                    .where((u) => u.uid != currentUid)
                    .toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text('No users found for "$_query"',
                        style: TextStyle(
                            color: AppColors.brown.withValues(alpha: 0.5))));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final user = filtered[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      leading: AvatarWidget(
                        name:    user.displayName,
                        photoUrl: user.photoUrl,
                        size:    44,
                        showOnline: true,
                        isOnline:   user.isOnline,
                      ),
                      title: Text(user.displayName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(user.email,
                          style: const TextStyle(fontSize: 12)),
                      trailing: _loading
                          ? const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.burgundy))
                          : const Icon(Icons.chat_outlined,
                              color: AppColors.burgundy),
                      onTap: () => _startChat(user),
                    );
                  },
                );
              },
            ),
    );
  }
}