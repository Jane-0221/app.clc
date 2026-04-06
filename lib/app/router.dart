import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/home/home_page.dart';
import '../presentation/ledger/ledger_page.dart';
import '../presentation/profile/profile_page.dart';
import '../presentation/shell/app_shell.dart';
import '../presentation/stats/stats_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _branchNavigatorKeys = List<GlobalKey<NavigatorState>>.generate(
  4,
  (_) => GlobalKey<NavigatorState>(),
);

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _branchNavigatorKeys[0],
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: HomePage()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _branchNavigatorKeys[1],
            routes: [
              GoRoute(
                path: '/ledger',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: LedgerPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _branchNavigatorKeys[2],
            routes: [
              GoRoute(
                path: '/stats',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: StatsPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _branchNavigatorKeys[3],
            routes: [
              GoRoute(
                path: '/me',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: ProfilePage()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
