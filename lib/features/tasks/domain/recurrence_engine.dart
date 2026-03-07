import 'package:rrule/rrule.dart';
import 'package:task_gtd/features/tasks/domain/recurrence_model.dart';

/// Engine for calculating next occurrences of recurring tasks and parsing
/// natural language recurrence expressions.
abstract final class RecurrenceEngine {
  /// Calculates the next occurrence date for a recurring task.
  ///
  /// - [rruleString]: RFC 5545 RRULE string (e.g., "RRULE:FREQ=WEEKLY;BYDAY=MO").
  /// - [type]: Whether to calculate from the due date (fixed) or completion date (afterCompletion).
  /// - [fromDate]: The reference date — the current due date for fixed, or DateTime.now() for afterCompletion.
  ///
  /// Returns `null` if no more occurrences (e.g., RRULE with COUNT exhausted).
  static DateTime? calculateNextOccurrence(
    String rruleString,
    RecurrenceType type, {
    required DateTime fromDate,
  }) {
    try {
      final rule = RecurrenceRule.fromString(rruleString);

      if (type == RecurrenceType.afterCompletion) {
        // For after-completion: calculate interval from RRULE frequency/interval,
        // add to current time (completion moment).
        final now = DateTime.now();
        return _addInterval(now, rule);
      }

      // Fixed schedule: get instances starting from fromDate, return first after it.
      final utcFrom = fromDate.copyWith(isUtc: true);
      final instances = rule.getInstances(
        start: utcFrom,
        after: utcFrom,
        before: utcFrom.add(const Duration(days: 366 * 5)),
        includeBefore: true,
      );

      if (instances.isEmpty) return null;

      // Convert back to local time
      final next = instances.first;
      return DateTime(
        next.year,
        next.month,
        next.day,
        fromDate.hour,
        fromDate.minute,
      );
    } on Exception catch (_) {
      return null;
    }
  }

  /// Adds the interval defined by the RRULE to a base date.
  ///
  /// Used for "after completion" mode where we simply add the frequency
  /// interval to the completion time.
  static DateTime _addInterval(DateTime base, RecurrenceRule rule) {
    final interval = rule.actualInterval;

    return switch (rule.frequency) {
      Frequency.daily => base.add(Duration(days: interval)),
      Frequency.weekly => base.add(Duration(days: 7 * interval)),
      Frequency.monthly => DateTime(
          base.year,
          base.month + interval,
          base.day,
          base.hour,
          base.minute,
        ),
      Frequency.yearly => DateTime(
          base.year + interval,
          base.month,
          base.day,
          base.hour,
          base.minute,
        ),
      _ => base.add(Duration(days: interval)),
    };
  }

  /// Parses common natural language recurrence expressions into RRULE strings.
  ///
  /// Supported patterns:
  /// - "daily" → RRULE:FREQ=DAILY
  /// - "every day" → RRULE:FREQ=DAILY
  /// - "every N days" → RRULE:FREQ=DAILY;INTERVAL=N
  /// - "weekly" → RRULE:FREQ=WEEKLY
  /// - "every week" → RRULE:FREQ=WEEKLY
  /// - "every Monday" → RRULE:FREQ=WEEKLY;BYDAY=MO
  /// - "every N weeks" → RRULE:FREQ=WEEKLY;INTERVAL=N
  /// - "monthly" → RRULE:FREQ=MONTHLY
  /// - "every month" → RRULE:FREQ=MONTHLY
  /// - "every N months" → RRULE:FREQ=MONTHLY;INTERVAL=N
  /// - "first of month" → RRULE:FREQ=MONTHLY;BYMONTHDAY=1
  /// - "every weekday" → RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR
  /// - "yearly" / "every year" → RRULE:FREQ=YEARLY
  ///
  /// Returns `null` if the text is not recognized.
  static String? parseNaturalLanguage(String text) {
    final normalized = text.trim().toLowerCase();

    // Simple frequency words
    if (normalized == 'daily' || normalized == 'every day') {
      return 'RRULE:FREQ=DAILY';
    }
    if (normalized == 'weekly' || normalized == 'every week') {
      return 'RRULE:FREQ=WEEKLY';
    }
    if (normalized == 'monthly' || normalized == 'every month') {
      return 'RRULE:FREQ=MONTHLY';
    }
    if (normalized == 'yearly' || normalized == 'every year' || normalized == 'annually') {
      return 'RRULE:FREQ=YEARLY';
    }
    if (normalized == 'every weekday' || normalized == 'weekdays') {
      return 'RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR';
    }

    // "first of month" / "1st of month"
    if (RegExp(r'^(first|1st)\s+of\s+(the\s+)?month$').hasMatch(normalized)) {
      return 'RRULE:FREQ=MONTHLY;BYMONTHDAY=1';
    }

    // "last day of month"
    if (RegExp(r'^last\s+day\s+of\s+(the\s+)?month$').hasMatch(normalized)) {
      return 'RRULE:FREQ=MONTHLY;BYMONTHDAY=-1';
    }

    // "every Monday", "every Tuesday", etc.
    final dayMatch = RegExp(r'^every\s+(monday|tuesday|wednesday|thursday|friday|saturday|sunday)$')
        .firstMatch(normalized);
    if (dayMatch != null) {
      final dayCode = _dayNameToCode(dayMatch.group(1)!);
      if (dayCode != null) {
        return 'RRULE:FREQ=WEEKLY;BYDAY=$dayCode';
      }
    }

    // "every N days/weeks/months/years"
    final intervalMatch = RegExp(r'^every\s+(\d+)\s+(days?|weeks?|months?|years?)$')
        .firstMatch(normalized);
    if (intervalMatch != null) {
      final n = int.tryParse(intervalMatch.group(1)!);
      final unit = intervalMatch.group(2)!;
      if (n != null && n > 0) {
        final freq = switch (unit) {
          'day' || 'days' => 'DAILY',
          'week' || 'weeks' => 'WEEKLY',
          'month' || 'months' => 'MONTHLY',
          'year' || 'years' => 'YEARLY',
          _ => null,
        };
        if (freq != null) {
          if (n == 1) return 'RRULE:FREQ=$freq';
          return 'RRULE:FREQ=$freq;INTERVAL=$n';
        }
      }
    }

    return null;
  }

  /// Generates the next N occurrence dates for preview.
  ///
  /// Returns up to [count] dates starting from [fromDate].
  static List<DateTime> previewOccurrences(
    String rruleString, {
    required DateTime fromDate,
    int count = 3,
  }) {
    try {
      final rule = RecurrenceRule.fromString(rruleString);
      final utcFrom = fromDate.copyWith(isUtc: true);
      final instances = rule.getInstances(
        start: utcFrom,
        after: utcFrom,
        before: utcFrom.add(const Duration(days: 366 * 5)),
        includeBefore: true,
      );

      return instances.take(count).map((dt) {
        return DateTime(dt.year, dt.month, dt.day, fromDate.hour, fromDate.minute);
      }).toList();
    } on Exception catch (_) {
      return [];
    }
  }

  static String? _dayNameToCode(String name) {
    return switch (name) {
      'monday' => 'MO',
      'tuesday' => 'TU',
      'wednesday' => 'WE',
      'thursday' => 'TH',
      'friday' => 'FR',
      'saturday' => 'SA',
      'sunday' => 'SU',
      _ => null,
    };
  }
}
