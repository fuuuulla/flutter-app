import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class RouteGuard {
  static String? redirect(WidgetRef ref, GoRouterState state) {
    final authAsync = ref.read(authStateProvider);
    final isLoggedIn = authAsync.asData?.value != null;
    final isLoading  = authAsync.isLoading;

    if (isLoading) return null;

    final onAuthPage = state.matchedLocation == '/login'  ||
                       state.matchedLocation == '/register';

    if (!isLoggedIn && !onAuthPage) return '/login';
    if ( isLoggedIn &&  onAuthPage) return '/';
    return null;
  }
}