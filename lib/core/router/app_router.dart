import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/create_merchant_account_screen.dart';
import '../../features/auth/presentation/merchant_login_screen.dart';
import '../../features/profile/presentation/merchant_profile_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const MerchantLoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const CreateMerchantAccountScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const MerchantProfileScreen(),
      ),
    ],
  );
});
