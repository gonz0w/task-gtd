import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/tasks/domain/recurrence_engine.dart';
import 'package:task_gtd/features/tasks/domain/recurrence_model.dart';

/// Structured recurrence picker for the task detail panel.
///
/// Features:
/// - Natural language input at top (e.g., "every Monday")
/// - Frequency selector: Daily, Weekly, Monthly, Yearly
/// - Interval input: "Every [N] [frequency]"
/// - Day selection for weekly frequency (M T W T F S S)
/// - Monthly options: "On day [N]" or "On the [1st/2nd/3rd/last] [weekday]"
/// - Type toggle: Fixed schedule vs After completion
/// - Preview of next 3 occurrence dates
/// - Clear button to remove recurrence
class RecurrencePicker extends StatefulWidget {
  const RecurrencePicker({
    required this.onChanged,
    this.initialRrule,
    this.initialType,
    this.dueDate,
    super.key,
  });

  /// Current RRULE string, or null if no recurrence set.
  final String? initialRrule;

  /// Current recurrence type ('fixed' or 'after_completion').
  final String? initialType;

  /// Current due date for preview calculations.
  final DateTime? dueDate;

  /// Called when recurrence changes. Passes (rruleString, recurrenceType)
  /// or (null, null) when cleared.
  final void Function(String? rrule, String? type) onChanged;

  @override
  State<RecurrencePicker> createState() => _RecurrencePickerState();
}

class _RecurrencePickerState extends State<RecurrencePicker> {
  final _nlController = TextEditingController();

  // Structured picker state
  _FrequencyOption _frequency = _FrequencyOption.weekly;
  int _interval = 1;
  final Set<int> _selectedDays = {};
  int _monthDay = 1;
  RecurrenceType _recurrenceType = RecurrenceType.fixed;

  @override
  void initState() {
    super.initState();
    _recurrenceType = RecurrenceType.fromString(widget.initialType) ??
        RecurrenceType.fixed;
    if (widget.initialRrule != null) {
      _parseInitialRrule(widget.initialRrule!);
    }
  }

  void _parseInitialRrule(String rrule) {
    // Simple parser to set the structured picker state from an existing RRULE
    final parts = rrule.replaceFirst('RRULE:', '').split(';');
    final params = <String, String>{};
    for (final part in parts) {
      final kv = part.split('=');
      if (kv.length == 2) {
        params[kv[0]] = kv[1];
      }
    }

    // Frequency
    final freq = params['FREQ'];
    _frequency = switch (freq) {
      'DAILY' => _FrequencyOption.daily,
      'WEEKLY' => _FrequencyOption.weekly,
      'MONTHLY' => _FrequencyOption.monthly,
      'YEARLY' => _FrequencyOption.yearly,
      _ => _FrequencyOption.weekly,
    };

    // Interval
    final intervalStr = params['INTERVAL'];
    if (intervalStr != null) {
      _interval = int.tryParse(intervalStr) ?? 1;
    }

    // Days for weekly
    final byDay = params['BYDAY'];
    if (byDay != null) {
      _selectedDays.clear();
      for (final dayCode in byDay.split(',')) {
        final day = _dayCodeToWeekday(dayCode.trim());
        if (day != null) _selectedDays.add(day);
      }
    }

    // Month day
    final byMonthDay = params['BYMONTHDAY'];
    if (byMonthDay != null) {
      _monthDay = int.tryParse(byMonthDay) ?? 1;
    }
  }

  String _buildRrule() {
    final parts = <String>['RRULE:FREQ=${_frequency.rruleFreq}'];

    if (_interval > 1) {
      parts.add('INTERVAL=$_interval');
    }

    if (_frequency == _FrequencyOption.weekly && _selectedDays.isNotEmpty) {
      final dayCodes = _selectedDays.map(_weekdayToCode).toList()..sort();
      parts.add('BYDAY=${dayCodes.join(",")}');
    }

    if (_frequency == _FrequencyOption.monthly) {
      parts.add('BYMONTHDAY=$_monthDay');
    }

    return parts.join(';');
  }

  void _notifyChange() {
    final rrule = _buildRrule();
    widget.onChanged(rrule, _recurrenceType.toDbString());
  }

  void _handleNaturalLanguage(String text) {
    final rrule = RecurrenceEngine.parseNaturalLanguage(text);
    if (rrule != null) {
      setState(() {
        _parseInitialRrule(rrule);
      });
      _notifyChange();
    }
  }

  void _clearRecurrence() {
    setState(() {
      _nlController.clear();
      _frequency = _FrequencyOption.weekly;
      _interval = 1;
      _selectedDays.clear();
      _monthDay = 1;
      _recurrenceType = RecurrenceType.fixed;
    });
    widget.onChanged(null, null);
  }

  @override
  void dispose() {
    _nlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentRrule = _buildRrule();
    final displayText = RecurrenceDisplay.toHumanReadable(currentRrule);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Natural language input ────────────────────────────
        TextField(
          controller: _nlController,
          decoration: InputDecoration(
            hintText: 'Type: "every Monday", "daily", "every 2 weeks"...',
            hintStyle: const TextStyle(
              color: AppColors.textHint,
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.auto_awesome,
              size: 18,
              color: AppColors.textHint,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.sm,
            ),
          ),
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          onSubmitted: _handleNaturalLanguage,
        ),

        const SizedBox(height: Spacing.lg),

        // ── Frequency selector ─────────────────────────────────
        Text(
          'Frequency',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        SegmentedButton<_FrequencyOption>(
          segments: const [
            ButtonSegment(
              value: _FrequencyOption.daily,
              label: Text('Daily', style: TextStyle(fontSize: 12)),
            ),
            ButtonSegment(
              value: _FrequencyOption.weekly,
              label: Text('Weekly', style: TextStyle(fontSize: 12)),
            ),
            ButtonSegment(
              value: _FrequencyOption.monthly,
              label: Text('Monthly', style: TextStyle(fontSize: 12)),
            ),
            ButtonSegment(
              value: _FrequencyOption.yearly,
              label: Text('Yearly', style: TextStyle(fontSize: 12)),
            ),
          ],
          selected: {_frequency},
          onSelectionChanged: (selected) {
            setState(() {
              _frequency = selected.first;
              _selectedDays.clear();
            });
            _notifyChange();
          },
          showSelectedIcon: false,
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: WidgetStatePropertyAll(
              theme.textTheme.bodySmall,
            ),
          ),
        ),

        const SizedBox(height: Spacing.md),

        // ── Interval input ──────────────────────────────────────
        Row(
          children: [
            Text(
              'Every',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            SizedBox(
              width: 50,
              child: TextField(
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Spacing.sm,
                    vertical: Spacing.sm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                style: const TextStyle(fontSize: 13),
                controller: TextEditingController(text: '$_interval'),
                onChanged: (value) {
                  final n = int.tryParse(value);
                  if (n != null && n > 0) {
                    setState(() => _interval = n);
                    _notifyChange();
                  }
                },
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Text(
              _frequency.pluralLabel(_interval),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),

        // ── Day selection (weekly only) ─────────────────────────
        if (_frequency == _FrequencyOption.weekly) ...[
          const SizedBox(height: Spacing.md),
          Text(
            'On days',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          _DayChips(
            selectedDays: _selectedDays,
            onChanged: (days) {
              setState(() {
                _selectedDays
                  ..clear()
                  ..addAll(days);
              });
              _notifyChange();
            },
          ),
        ],

        // ── Month day selection (monthly only) ──────────────────
        if (_frequency == _FrequencyOption.monthly) ...[
          const SizedBox(height: Spacing.md),
          Row(
            children: [
              Text(
                'On day',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: Spacing.sm),
              SizedBox(
                width: 50,
                child: TextField(
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Spacing.sm,
                      vertical: Spacing.sm,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  style: const TextStyle(fontSize: 13),
                  controller: TextEditingController(text: '$_monthDay'),
                  onChanged: (value) {
                    final n = int.tryParse(value);
                    if (n != null && n >= 1 && n <= 31) {
                      setState(() => _monthDay = n);
                      _notifyChange();
                    }
                  },
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                'of the month',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: Spacing.lg),

        // ── Type toggle ─────────────────────────────────────────
        Text(
          'Recurrence type',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        _TypeToggle(
          type: _recurrenceType,
          onChanged: (type) {
            setState(() => _recurrenceType = type);
            _notifyChange();
          },
        ),

        const SizedBox(height: Spacing.lg),

        // ── Preview ─────────────────────────────────────────────
        _OccurrencePreview(
          rrule: currentRrule,
          dueDate: widget.dueDate,
        ),

        const SizedBox(height: Spacing.md),

        // ── Summary + Clear ─────────────────────────────────────
        Row(
          children: [
            const Icon(
              Icons.repeat_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Text(
                displayText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _clearRecurrence,
              icon: const Icon(Icons.close, size: 14),
              label: const Text('Clear'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
                textStyle: const TextStyle(fontSize: 12),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static int? _dayCodeToWeekday(String code) {
    return switch (code) {
      'MO' => DateTime.monday,
      'TU' => DateTime.tuesday,
      'WE' => DateTime.wednesday,
      'TH' => DateTime.thursday,
      'FR' => DateTime.friday,
      'SA' => DateTime.saturday,
      'SU' => DateTime.sunday,
      _ => null,
    };
  }

  static String _weekdayToCode(int day) {
    return switch (day) {
      DateTime.monday => 'MO',
      DateTime.tuesday => 'TU',
      DateTime.wednesday => 'WE',
      DateTime.thursday => 'TH',
      DateTime.friday => 'FR',
      DateTime.saturday => 'SA',
      DateTime.sunday => 'SU',
      _ => 'MO',
    };
  }
}

/// Frequency options for the structured picker.
enum _FrequencyOption {
  daily('DAILY'),
  weekly('WEEKLY'),
  monthly('MONTHLY'),
  yearly('YEARLY');

  const _FrequencyOption(this.rruleFreq);
  final String rruleFreq;

  String pluralLabel(int interval) {
    if (interval == 1) {
      return switch (this) {
        daily => 'day',
        weekly => 'week',
        monthly => 'month',
        yearly => 'year',
      };
    }
    return switch (this) {
      daily => 'days',
      weekly => 'weeks',
      monthly => 'months',
      yearly => 'years',
    };
  }
}

/// Row of day chips for weekly frequency (M T W T F S S).
class _DayChips extends StatelessWidget {
  const _DayChips({
    required this.selectedDays,
    required this.onChanged,
  });

  final Set<int> selectedDays;
  final ValueChanged<Set<int>> onChanged;

  static const _days = [
    (DateTime.monday, 'M'),
    (DateTime.tuesday, 'T'),
    (DateTime.wednesday, 'W'),
    (DateTime.thursday, 'T'),
    (DateTime.friday, 'F'),
    (DateTime.saturday, 'S'),
    (DateTime.sunday, 'S'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: _days.map((entry) {
        final (day, label) = entry;
        final isSelected = selectedDays.contains(day);
        return Padding(
          padding: const EdgeInsets.only(right: Spacing.xs),
          child: InkWell(
            onTap: () {
              final updated = Set<int>.from(selectedDays);
              if (isSelected) {
                updated.remove(day);
              } else {
                updated.add(day);
              }
              onChanged(updated);
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.surface : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Toggle between Fixed schedule and After completion.
class _TypeToggle extends StatelessWidget {
  const _TypeToggle({
    required this.type,
    required this.onChanged,
  });

  final RecurrenceType type;
  final ValueChanged<RecurrenceType> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TypeOption(
          title: 'Fixed schedule',
          subtitle: 'Repeats based on the due date',
          isSelected: type == RecurrenceType.fixed,
          onTap: () => onChanged(RecurrenceType.fixed),
          theme: theme,
        ),
        const SizedBox(height: Spacing.xs),
        _TypeOption(
          title: 'After completion',
          subtitle: 'Repeats based on when you complete it',
          isSelected: type == RecurrenceType.afterCompletion,
          onTap: () => onChanged(RecurrenceType.afterCompletion),
          theme: theme,
        ),
      ],
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    required this.theme,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.xs, horizontal: Spacing.xs),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textHint,
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textHint,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows the next 3 occurrence dates as a preview.
class _OccurrencePreview extends StatelessWidget {
  const _OccurrencePreview({
    required this.rrule,
    this.dueDate,
  });

  final String rrule;
  final DateTime? dueDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fromDate = dueDate ?? DateTime.now();
    final previews = RecurrenceEngine.previewOccurrences(
      rrule,
      fromDate: fromDate,
    );

    if (previews.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Next occurrences',
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        ...previews.map((date) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              children: [
                const Icon(
                  Icons.circle,
                  size: 5,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: Spacing.sm),
                Text(
                  _formatPreviewDate(date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  static String _formatPreviewDate(DateTime date) {
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday',
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final dayOfWeek = weekdays[date.weekday - 1];
    return '$dayOfWeek, ${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
