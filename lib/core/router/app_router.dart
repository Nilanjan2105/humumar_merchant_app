import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/create_merchant_account_screen.dart';
import '../../features/auth/presentation/merchant_login_screen.dart';
import '../../features/catalogue/domain/catalogue_models.dart';
import '../../features/catalogue/presentation/add_product_screen.dart';
import '../../features/catalogue/presentation/all_products_screen.dart';
import '../../features/catalogue/presentation/catalogue_screen.dart';
import '../../features/catalogue/presentation/categories_screen.dart';
import '../../features/catalogue/presentation/inventory_screen.dart';
import '../../features/catalogue/presentation/variants_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/profile/presentation/merchant_profile_screen.dart';
import '../../features/shell/presentation/merchant_shell_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _ordersNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'orders');
final _dashboardNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'dashboard');
final _catalogueNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'catalogue');
final _profileNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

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
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MerchantShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _ordersNavigatorKey,
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _dashboardNavigatorKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _catalogueNavigatorKey,
            routes: [
              GoRoute(
                path: '/catalogue',
                builder: (context, state) => const CatalogueScreen(),
                routes: [
                  GoRoute(
                    path: 'products',
                    builder: (context, state) => const AllProductsScreen(),
                    routes: [
                      GoRoute(
                        path: 'add',
                        builder: (context, state) => AddProductScreen(
                          existingItem: state.extra as CatalogueItem?,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'categories',
                    builder: (context, state) => const CategoriesScreen(),
                  ),
                  GoRoute(
                    path: 'variants',
                    builder: (context, state) => const VariantsScreen(),
                  ),
                  GoRoute(
                    path: 'inventory',
                    builder: (context, state) => const InventoryScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _profileNavigatorKey,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const MerchantProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
