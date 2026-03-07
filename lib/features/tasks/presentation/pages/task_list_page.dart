import 'package:flutter/material.dart';

/// Generic task list page that displays the section name.
///
/// Each GTD section (Inbox, Today, Upcoming, etc.) routes to this page
/// with a different [section] parameter. In Plan 03, this will be replaced
/// with actual task data and list rendering.
class TaskListPage extends StatelessWidget {
  const TaskListPage({required this.section, super.key});

  /// The GTD section this page represents (e.g., 'Inbox', 'Today').
  final String section;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        section,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
