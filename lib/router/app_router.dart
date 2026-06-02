import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/profile_setup_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/home/search_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/chat/group_info_screen.dart';
import '../screens/chat/media_viewer_screen.dart';
import '../screens/notes/notes_screen.dart';
import '../screens/notes/note_editor_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/settings_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<bool>(false);

  ref.listen(authStateProvider, (_, next) {
    authNotifier.value = next.asData?.value != null;
  });

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final loggedIn   = authNotifier.value;
      final onAuthPage = state.matchedLocation == '/login' ||
                         state.matchedLocation == '/register';
      if (!loggedIn && !onAuthPage) return '/login';
      if ( loggedIn &&  onAuthPage) return '/';
      return null;
    },
    routes: [
      // Auth
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        name: 'profile-setup',
        builder: (_, __) => const ProfileSetupScreen(),
      ),

      // Home (shell)
      GoRoute(
        path: '/',
        name: 'home',
        builder: (_, __) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'search',
            name: 'search',
            builder: (_, __) => const SearchScreen(),
          ),
        ],
      ),

      // Chat
      GoRoute(
        path: '/chat/:convId',
        name: 'chat',
        builder: (_, state) => ChatScreen(
          conversationId:   state.pathParameters['convId']!,
          conversationName: state.uri.queryParameters['name'] ?? '',
          isGroup: state.uri.queryParameters['group'] == 'true',
        ),
        routes: [
          GoRoute(
            path: 'group-info',
            name: 'group-info',
            builder: (_, state) => GroupInfoScreen(
              conversationId: state.pathParameters['convId']!,
            ),
          ),
          GoRoute(
            path: 'notes',
            name: 'chat-notes',
            builder: (_, state) => NotesScreen(
              conversationId:   state.pathParameters['convId']!,
              conversationName: state.uri.queryParameters['name'] ?? '',
            ),
            routes: [
              GoRoute(
                path: 'editor',
                name: 'note-editor',
                builder: (_, state) => NoteEditorScreen(
                  conversationId: state.pathParameters['convId']!,
                  noteId: state.uri.queryParameters['noteId'],
                ),
              ),
            ],
          ),
        ],
      ),

      // Media viewer
      GoRoute(
        path: '/media',
        name: 'media',
        builder: (_, state) => MediaViewerScreen(
          url:      state.uri.queryParameters['url']!,
          isImage:  state.uri.queryParameters['isImage'] == 'true',
          fileName: state.uri.queryParameters['name'] ?? '',
        ),
      ),

      // Profile & settings
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});