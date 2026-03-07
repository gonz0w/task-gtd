import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/shell/presentation/pages/shell_page.dart';
import 'package:task_gtd/features/tasks/presentation/pages/task_list_page.dart';

part 'app_router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Provides the [GoRouter] instance for the entire app.
///
/// Uses [StatefulShellRoute.indexedStack] so each GTD section
/// preserves its own navigation state independently.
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                builder: (context, state) =>
                    const TaskListPage(section: 'Inbox'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) =>
                    const TaskListPage(section: 'Today'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/upcoming',
                builder: (context, state) =>
                    const TaskListPage(section: 'Upcoming'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/anytime',
                builder: (context, state) =>
                    const TaskListPage(section: 'Anytime'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/someday',
                builder: (context, state) =>
                    const TaskListPage(section: 'Someday'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/logbook',
                builder: (context, state) =>
                    const TaskListPage(section: 'Logbook'),
              ),
            ],
          ),

          // ── Projects Group ────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/projects',
                builder: (context, state) =>
                    const TaskListPage(section: 'Projects'),
              ),
            ],
          ),

          // ── Areas Group ───────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/areas',
                builder: (context, state) =>
                    const TaskListPage(section: 'Areas'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
