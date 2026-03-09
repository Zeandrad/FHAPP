import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/personal_dashboard/presentation/pages/personal_home_page.dart';
import '../../features/student_dashboard/presentation/pages/student_home_page.dart';
import 'router_refresh_notifier.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authStateStream = ref.watch(authStateProvider.stream);
  final refreshNotifier = RouterRefreshNotifier(authStateStream);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/student',
        builder: (context, state) => const StudentHomePage(),
      ),
      GoRoute(
        path: '/personal',
        builder: (context, state) => const PersonalHomePage(),
      ),
    ],
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      if (authAsync.isLoading) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }

      final user = authAsync.valueOrNull;
      final onAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/splash';

      if (user == null) {
        return onAuthRoute ? null : '/login';
      }

      if (user.role == UserRole.personal && state.matchedLocation != '/personal') {
        return '/personal';
      }

      if (user.role == UserRole.student && state.matchedLocation != '/student') {
        return '/student';
      }

      return null;
    },
  );
});
