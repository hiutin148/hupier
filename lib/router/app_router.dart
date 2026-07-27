import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:hupier/features/account/presentation/pages/account_page.dart';
import 'package:hupier/features/account/presentation/pages/add_account_page.dart';
import 'package:hupier/features/account/domain/entities/account.dart';
import 'package:hupier/router/main_screen.dart';

class AppRouter {
  static const String add = 'add';
  static const String home = '/home';
  static const String category = '/category';
  static const String cart = '/cart';
  static const String account = '/account';
  static const String addAccount = '$account/$add';

  static final router = GoRouter(
    initialLocation: home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: home, builder: (context, state) => Placeholder()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: category,
                builder: (context, state) => Placeholder(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: cart, builder: (context, state) => Placeholder()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: account,
                builder: (context, state) => AccountPage(),
                routes: [
                  GoRoute(
                    path: add,
                    builder: (context, state) => AddAccountPage(
                      account: state.extra as Account?,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
