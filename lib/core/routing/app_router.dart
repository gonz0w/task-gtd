import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart' hide NoTransitionPage;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/routing/page_transitions.dart';
import 'package:task_gtd/core/theme/motion.dart';
import 'package:task_gtd/features/areas/presentation/pages/area_dashboard_page.dart';
import 'package:task_gtd/features/clarify/presentation/pages/clarify_page.dart';
import 'package:task_gtd/features/contexts/presentation/pages/context_management_page.dart';
import 'package:task_gtd/features/engage/presentation/pages/context_view_page.dart';
import 'package:task_gtd/features/engage/presentation/pages/next_actions_page.dart';
import 'package:task_gtd/features/projects/presentation/pages/project_detail_page.dart';
import 'package:task_gtd/features/review/presentation/pages/review_dashboard_page.dart';
import 'package:task_gtd/features/review/presentation/pages/review_wizard_page.dart';
import 'package:task_gtd/features/settings/presentation/pages/settings_page.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tags/presentation/pages/tag_management_page.dart';
import 'package:task_gtd/features/tasks/presentation/pages/logbook_page.dart';
import 'package:task_gtd/features/tasks/presentation/pages/someday_page.dart';
import 'package:task_gtd/features/tasks/presentation/pages/task_list_page.dart';
import 'package:task_gtd/features/tasks/presentation/pages/waiting_for_page.dart';

part 'app_router.g.dart';

/// Returns a [FadeThroughPage] or [NoTransitionPage] depending on the
/// system reduce-motion accessibility setting.
///
/// When reduce-motion is active, all page transitions use instant switch
/// to respect the user's accessibility preference.
Page<T> _fadeThroughOrNone<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  if (shouldReduceMotion(context)) {
    return NoTransitionPage<T>(key: state.pageKey, child: child);
  }
  return FadeThroughPage<T>(key: state.pageKey, child: child);
}

/// Returns a [SharedAxisPage] or [NoTransitionPage] depending on the
/// system reduce-motion accessibility setting.
Page<T> _sharedAxisOrNone<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  if (shouldReduceMotion(context)) {
    return NoTransitionPage<T>(key: state.pageKey, child: child);
  }
  return SharedAxisPage<T>(key: state.pageKey, child: child);
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Provides the [GoRouter] instance for the entire app.
///
/// Uses [StatefulShellRoute.indexedStack] so each GTD section
/// preserves its own navigation state independently.
///
/// Branch index mapping:
///   0: Inbox, 1: Today, 2: Upcoming, 3: Next Actions,
///   4: Someday, 5: Waiting For, 6: Logbook,
///   7: Contexts, 8: Tags, 9: Clarify, 10: Dashboard, 11: Review,
///   12: Projects, 13: Areas, 14: Settings
@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/inbox',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellPage(navigationShell: navigationShell);
        },
        branches: [
          // ── Top Group (no header) ──────────────────────────
          // 0: Inbox
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const TaskListPage(section: 'Inbox'),
                ),
              ),
            ],
          ),
          // 1: Today
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const TaskListPage(section: 'Today'),
                ),
              ),
            ],
          ),
          // 2: Upcoming
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/upcoming',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const TaskListPage(section: 'Upcoming'),
                ),
              ),
            ],
          ),
          // 3: Next Actions (was Anytime)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/next-actions',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const NextActionsPage(),
                ),
              ),
            ],
          ),
          // 4: Someday
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/someday',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const SomedayPage(),
                ),
              ),
            ],
          ),
          // 5: Waiting For
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/waiting-for',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const WaitingForPage(),
                ),
              ),
            ],
          ),
          // 6: Logbook
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/logbook',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const LogbookPage(),
                ),
              ),
            ],
          ),

          // ── Management Pages ──────────────────────────────
          // 7: Contexts
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/contexts',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const ContextManagementPage(),
                ),
                routes: [
                  GoRoute(
                    path: ':contextId',
                    pageBuilder: (context, state) {
                      final contextId =
                          state.pathParameters['contextId']!;
                      return _sharedAxisOrNone(
                        context: context,
                        state: state,
                        child: ContextViewPage(contextId: contextId),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          // 8: Tags
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tags',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const TagManagementPage(),
                ),
              ),
            ],
          ),

          // ── Clarify Page ────────────────────────────────────
          // 9: Clarify/Triage (inbox processing)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/clarify',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const ClarifyPage(),
                ),
              ),
            ],
          ),

          // ── Dashboard Page ──────────────────────────────────
          // 10: Review Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const ReviewDashboardPage(),
                ),
              ),
            ],
          ),

          // ── Review Page ──────────────────────────────────────
          // 11: Review Wizard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/review',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const ReviewWizardPage(),
                ),
              ),
            ],
          ),

          // ── Dynamic Project Routes ────────────────────────
          // 12+: Individual projects (dynamic, one branch per project)
          // Sidebar navigates via goBranch for static items (0-11),
          // and context.go('/projects/:id') for dynamic projects.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/projects',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const TaskListPage(section: 'Projects'),
                ),
                routes: [
                  GoRoute(
                    path: ':projectId',
                    pageBuilder: (context, state) {
                      final projectId =
                          state.pathParameters['projectId']!;
                      return _sharedAxisOrNone(
                        context: context,
                        state: state,
                        child: ProjectDetailPage(projectId: projectId),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          // 13: Areas overview
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/areas',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const TaskListPage(section: 'Areas'),
                ),
                routes: [
                  GoRoute(
                    path: ':areaId',
                    pageBuilder: (context, state) {
                      final areaId =
                          state.pathParameters['areaId']!;
                      return _sharedAxisOrNone(
                        context: context,
                        state: state,
                        child: AreaDashboardPage(areaId: areaId),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          // 14: Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                pageBuilder: (context, state) => _fadeThroughOrNone(
                  context: context,
                  state: state,
                  child: const SettingsPage(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
