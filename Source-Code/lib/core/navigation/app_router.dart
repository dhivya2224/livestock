import 'package:go_router/go_router.dart';

import '../../features/add_record/screens/add_record_screen.dart';
import '../../features/animals/screens/animals_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/health_history/screens/health_history_screen.dart';
import '../../features/reports/screens/reports_screen.dart';
import 'app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/animals',
              builder: (context, state) => const AnimalsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/add-record',
              builder: (context, state) => const AddRecordScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/health-history',
              builder: (context, state) => const HealthHistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reports',
              builder: (context, state) => const ReportsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
