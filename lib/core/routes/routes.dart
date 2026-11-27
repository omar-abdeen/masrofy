import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:masrofy/core/routes/app_routes.dart';
import 'package:masrofy/core/service/firebase_service.dart';
import 'package:masrofy/features/auth/view/pages/auth_page.dart';
import 'package:masrofy/features/debts/view/pages/debts_page.dart';
import 'package:masrofy/features/goals/view/pages/goals_page.dart';
import 'package:masrofy/features/home/view/pages/home_page.dart';
import 'package:masrofy/features/income/view/pages/income_page.dart';

/// A [ChangeNotifier] that listens to Firebase auth state changes
/// and notifies GoRouter to re-evaluate its redirect logic.
class AuthStateNotifier extends ChangeNotifier {
  late final StreamSubscription<User?> _subscription;

  AuthStateNotifier(FirebaseAuth auth) {
    _subscription = auth.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.read(firebaseAuthProvider);
  final authNotifier = AuthStateNotifier(auth);
  ref.onDispose(() => authNotifier.dispose());

  return GoRouter(
    initialLocation: AppRoutes.auth,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isLoggedIn = auth.currentUser != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.auth;
      if (!isLoggedIn) {
        return isAuthRoute ? null : AppRoutes.auth;
      }
      if (isAuthRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.auth, builder: (context, state) => AuthPage()),
      GoRoute(path: AppRoutes.home, builder: (context, state) => HomePage()),
      GoRoute(path: AppRoutes.goals, builder: (context, state) => GoalsPage()),
      GoRoute(path: AppRoutes.debts, builder: (context, state) => DebtsPage()),
      GoRoute(
        path: AppRoutes.income,
        builder: (context, state) => IncomePage(),
      ),
      GoRoute(
        path: AppRoutes.legacyDebts,
        redirect: (context, state) => AppRoutes.debts,
      ),
      GoRoute(
        path: AppRoutes.legacyIncome,
        redirect: (context, state) => AppRoutes.income,
      ),
    ],
  );
});
