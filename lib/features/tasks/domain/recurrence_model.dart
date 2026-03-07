import 'package:rrule/rrule.dart';

/// Recurrence type: determines how the next occurrence is calculated.
///
/// - [fixed]: Next occurrence calculated from the due date (e.g., "team meeting every Monday").
/// - [afterCompletion]: Next occurrence calculated from completion date (e.g., "water plants every 5 days").
enum RecurrenceType {
  /// Repeats based on the due date — cadence is locked to the calendar.
  fixed,

  /// Repeats based on when you complete it — interval from completion date.
  afterCompletion;

  /// Converts a database string to [RecurrenceType].
  static RecurrenceType? fromString(String? value) {
    return switch (value) {
      'fixed' => RecurrenceType.fixed,
      'after_completion' => RecurrenceType.afterCompletion,
      _ => null,
    };
  }

  /// Converts to database string representation.
  String toDbString() {
    return switch (this) {
      RecurrenceType.fixed => 'fixed',
      RecurrenceType.afterCompletion => 'after_completion',
    };
  }
}

/// Helpers for displaying RRULE strings as human-readable text.
abstract final class RecurrenceDisplay {
  /// Converts an RRULE string to human-readable text.
  ///
  /// Examples:
  /// - "RRULE:FREQ=DAILY" → "Daily"
  /// - "RRULE:FREQ=WEEKLY;BYDAY=MO" → "Every Monday"
  /// - "RRULE:FREQ=MONTHLY;BYMONTHDAY=1" → "Monthly on the 1st"
  /// - "RRULE:FREQ=WEEKLY;INTERVAL=2" → "Every 2 weeks"
  static String toHumanReadable(String rruleString) {
    try {
      final rule = RecurrenceRule.fromString(rruleString);
      return _formatRule(rule);
    } on FormatException catch (_) {
      // Fallback: strip RRULE prefix and show raw
      return rruleString.replaceFirst('RRULE:', '');
    }
  }

  static String _formatRule(RecurrenceRule rule) {
    final interval = rule.actualInterval;

    final freq = rule.frequency;
    if (freq == Frequency.daily) {
      return interval == 1 ? 'Daily' : 'Every $interval days';
    }
    if (freq == Frequency.weekly) return _formatWeekly(rule, interval);
    if (freq == Frequency.monthly) return _formatMonthly(rule, interval);
    if (freq == Frequency.yearly) {
      return interval == 1 ? 'Yearly' : 'Every $interval years';
    }
    return 'Repeating';
  }

  static String _formatWeekly(RecurrenceRule rule, int interval) {
    final days = rule.byWeekDays;
    if (days.isNotEmpty) {
      final dayNames = days.map((d) => _weekdayName(d.day)).toList();
      if (interval == 1) {
        if (dayNames.length == 5 &&
            !dayNames.contains('Saturday') &&
            !dayNames.contains('Sunday')) {
          return 'Every weekday';
        }
        if (dayNames.length == 1) {
          return 'Every ${dayNames.first}';
        }
        return 'Every ${dayNames.join(', ')}';
      }
      return 'Every $interval weeks on ${dayNames.join(', ')}';
    }
    if (interval == 1) return 'Weekly';
    return 'Every $interval weeks';
  }

  static String _formatMonthly(RecurrenceRule rule, int interval) {
    final monthDays = rule.byMonthDays;
    final weekDays = rule.byWeekDays;
    if (monthDays.isNotEmpty) {
      final day = monthDays.first;
      if (interval == 1) return 'Monthly on the ${_ordinal(day)}';
      return 'Every $interval months on the ${_ordinal(day)}';
    }
    if (weekDays.isNotEmpty) {
      final wd = weekDays.first;
      final dayName = _weekdayName(wd.day);
      if (wd.occurrence != null) {
        final pos = _ordinal(wd.occurrence!);
        if (interval == 1) return 'Monthly on the $pos $dayName';
        return 'Every $interval months on the $pos $dayName';
      }
      if (interval == 1) return 'Monthly on $dayName';
      return 'Every $interval months on $dayName';
    }
    if (interval == 1) return 'Monthly';
    return 'Every $interval months';
  }

  static String _weekdayName(int day) {
    return switch (day) {
      DateTime.monday => 'Monday',
      DateTime.tuesday => 'Tuesday',
      DateTime.wednesday => 'Wednesday',
      DateTime.thursday => 'Thursday',
      DateTime.friday => 'Friday',
      DateTime.saturday => 'Saturday',
      DateTime.sunday => 'Sunday',
      _ => 'Day $day',
    };
  }

  static String _ordinal(int n) {
    final abs = n.abs();
    if (n == -1) return 'last';
    if (abs >= 11 && abs <= 13) return '${n}th';
    return switch (abs % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }
}
