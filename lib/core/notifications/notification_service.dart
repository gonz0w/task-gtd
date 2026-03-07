import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Service managing OS-native notifications for due task reminders.
///
/// Handles initialization, scheduling, and cancellation of notifications.
/// Q1 (Important+Urgent) and overdue tasks produce persistent notifications.
/// Other tasks produce standard one-shot notifications.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Whether the service has been initialized successfully.
  bool get isInitialized => _initialized;

  /// Initializes timezone data and the notification plugin.
  ///
  /// Configures platform-specific settings for macOS and Linux.
  /// Requests notification permission on macOS.
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone data.
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(_resolveLocalTimezone()));

    // Platform-specific initialization settings.
    InitializationSettings initSettings;

    if (Platform.isMacOS) {
      const macSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      initSettings = const InitializationSettings(macOS: macSettings);
    } else if (Platform.isLinux) {
      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Open TaskGTD',
      );
      initSettings = const InitializationSettings(linux: linuxSettings);
    } else {
      // Fallback for other platforms (Windows, etc.)
      initSettings = const InitializationSettings();
    }

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    _initialized = true;
    debugPrint('NotificationService: Initialized');
  }

  /// Schedules a reminder notification for a task.
  ///
  /// Calculates notification time as [task.dueDate] minus [reminderOffset].
  /// Skips scheduling if the notification time is in the past.
  /// Q1 and overdue tasks get persistent notifications; others get one-shot.
  Future<void> scheduleTaskReminder(
    TaskModel task,
    Duration reminderOffset,
  ) async {
    if (!_initialized) return;
    if (task.dueDate == null) return;

    final notificationTime = task.dueDate!.subtract(reminderOffset);
    final now = DateTime.now();

    // Skip if notification time is in the past.
    if (notificationTime.isBefore(now)) return;

    final scheduledDate = tz.TZDateTime.from(notificationTime, tz.local);
    final id = task.id.hashCode;
    final isQ1 = task.eisenhowerQuadrant == 'q1';
    final isOverdue = task.dueDate!.isBefore(now);
    final isPersistent = isQ1 || isOverdue;

    NotificationDetails details;

    if (Platform.isMacOS) {
      details = NotificationDetails(
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: isPersistent,
          presentSound: true,
        ),
      );
    } else if (Platform.isLinux) {
      details = NotificationDetails(
        linux: LinuxNotificationDetails(
          urgency: isPersistent
              ? LinuxNotificationUrgency.critical
              : LinuxNotificationUrgency.normal,
        ),
      );
    } else {
      details = const NotificationDetails();
    }

    await _plugin.zonedSchedule(
      id,
      task.title,
      'Due ${_formatDueDate(task.dueDate!)}',
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: null,
    );

    debugPrint(
      'NotificationService: Scheduled reminder for "${task.title}" '
      'at $scheduledDate (persistent: $isPersistent)',
    );
  }

  /// Cancels a pending reminder for the given [taskId].
  Future<void> cancelTaskReminder(String taskId) async {
    if (!_initialized) return;
    await _plugin.cancel(taskId.hashCode);
  }

  /// Cancels all pending notifications and reschedules for all tasks
  /// with due dates using the given [offset].
  Future<void> rescheduleAllReminders(
    List<TaskModel> tasks,
    Duration offset,
  ) async {
    if (!_initialized) return;

    await _plugin.cancelAll();

    for (final task in tasks) {
      if (task.dueDate != null && !task.isCompleted) {
        await scheduleTaskReminder(task, offset);
      }
    }

    debugPrint(
      'NotificationService: Rescheduled reminders for '
      '${tasks.where((t) => t.dueDate != null && !t.isCompleted).length} tasks',
    );
  }

  /// Formats a due date for notification body text.
  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(date.year, date.month, date.day);
    final diff = dueDay.difference(today).inDays;

    if (diff == 0) return 'today';
    if (diff == 1) return 'tomorrow';
    if (diff == -1) return 'yesterday';
    if (diff < 0) return '${-diff} days ago';

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  /// Resolves the local timezone name for the timezone package.
  String _resolveLocalTimezone() {
    try {
      // On Linux/macOS, try to read /etc/timezone or TZ env var.
      final tzEnv = Platform.environment['TZ'];
      if (tzEnv != null && tzEnv.isNotEmpty) return tzEnv;

      if (Platform.isLinux) {
        final tzFile = File('/etc/timezone');
        if (tzFile.existsSync()) {
          return tzFile.readAsStringSync().trim();
        }
        // Fallback: read /etc/localtime symlink target.
        final link = Link('/etc/localtime');
        if (link.existsSync()) {
          final target = link.resolveSymbolicLinksSync();
          // e.g. /usr/share/zoneinfo/America/New_York
          final idx = target.indexOf('zoneinfo/');
          if (idx != -1) return target.substring(idx + 9);
        }
      }

      if (Platform.isMacOS) {
        // macOS: read /etc/localtime symlink.
        final link = Link('/etc/localtime');
        if (link.existsSync()) {
          final target = link.resolveSymbolicLinksSync();
          final idx = target.indexOf('zoneinfo/');
          if (idx != -1) return target.substring(idx + 9);
        }
      }
    } catch (e) {
      debugPrint('NotificationService: Failed to resolve timezone — $e');
    }

    // Ultimate fallback.
    return 'UTC';
  }

  /// Handles notification tap responses (navigate to task).
  void _onNotificationResponse(NotificationResponse response) {
    debugPrint(
      'NotificationService: Notification tapped — '
      'payload: ${response.payload}',
    );
    // Navigation to task detail would happen here via a global navigator key
    // or event bus. For now, just log the tap.
  }
}
