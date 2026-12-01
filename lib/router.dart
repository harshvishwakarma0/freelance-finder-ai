import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'pages/landing_page.dart';
import 'pages/auth_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/not_found_page.dart';

GoRouter buildRouter(AuthProvider authProvider) {
  return GoRouter(
    refreshListenable: authProvider,
    initialLocation: '/',
    redirect: (context, state) {
      final isAuth = authProvider.isAuthenticated;
      final isLoading = authProvider.status == AuthStatus.loading;
      if (isLoading) return null;

      final onAuthPage = state.matchedLocation == '/auth';
      final onDashboard = state.matchedLocation.startsWith('/dashboard');

      if (!isAuth && onDashboard) return '/auth';
      if (isAuth && onAuthPage) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (ctx, state) => const NoTransitionPage(
          child: LandingPage(),
        ),
      ),
      GoRoute(
        path: '/auth',
        pageBuilder: (ctx, state) => const NoTransitionPage(
          child: AuthPage(),
        ),
      ),
      GoRoute(
        path: '/dashboard',
        pageBuilder: (ctx, state) => const NoTransitionPage(
          child: DashboardPage(),
        ),
      ),
      GoRoute(
        path: '/404',
        pageBuilder: (ctx, state) => const NoTransitionPage(
          child: NotFoundPage(),
        ),
      ),
    ],
  );
}
