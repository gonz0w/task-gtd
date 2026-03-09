import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/focus/domain/task_suggestion_engine.dart';
import 'package:task_gtd/features/focus/presentation/providers/focus_session_providers.dart';
import 'package:task_gtd/features/focus/presentation/widgets/focus_suggestion_card.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

/// Step-by-step wizard for starting a focus session.
///
/// Three steps with AnimatedSwitcher + FadeThroughTransition:
///   1. Duration Selection — presets (15m, 25m, 45m, 1h, 2h) + custom slider
///   2. Energy Level — High / Medium / Low with time-of-day smart default
///   3. Task Suggestions — top pick + alternatives via FocusSuggestionCard
///
/// On task selection (or "Start anyway"), calls
/// `ref.read(focusSessionProvider.notifier).start(...)`.
class FocusWizard extends ConsumerStatefulWidget {
  const FocusWizard({super.key});

  @override
  ConsumerState<FocusWizard> createState() => _FocusWizardState();
}

class _FocusWizardState extends ConsumerState<FocusWizard> {
  int _currentStep = 0;
  int _selectedDuration = 25; // overridden from settings default in build()
  String _selectedEnergy = defaultEnergyForTimeOfDay();
  bool _useCustomDuration = false;
  double _customSliderValue = 25;
  bool _didInitDefaults = false;

  /// Skipped suggestion indices — used to cycle through suggestions.
  final Set<int> _skippedIndices = {};

  static const _presets = [15, 25, 45, 60, 120];
  static const _presetLabels = ['15m', '25m', '45m', '1h', '2h'];

  void _next() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    }
  }

  void _back() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _startSession({String? taskId, String? taskTitle, int? estimatedMinutes}) {
    ref.read(focusSessionProvider.notifier).start(
          durationMinutes: _selectedDuration,
          energyLevel: _selectedEnergy,
          initialTaskId: taskId,
          initialTaskTitle: taskTitle,
          initialEstimatedMinutes: estimatedMinutes,
        );
  }

  @override
  Widget build(BuildContext context) {
    // Pre-fill duration from settings default (once).
    if (!_didInitDefaults) {
      _didInitDefaults = true;
      final settingsDuration =
          ref.read(defaultFocusDurationProvider).asData?.value;
      if (settingsDuration != null) {
        _selectedDuration = settingsDuration;
        _customSliderValue = settingsDuration.toDouble();
        // Check if the settings value matches a preset.
        if (!_presets.contains(settingsDuration)) {
          _useCustomDuration = true;
        }
      }
    }

    final isDark = AppColors.isDark(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.xxl,
        vertical: Spacing.xl,
      ),
      child: Column(
        children: [
          // Step indicator dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: Spacing.xs),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _currentStep
                      ? AppColors.warmAmber
                      : (isDark ? AppColors.darkBorder : AppColors.border),
                ),
              );
            }),
          ),
          const SizedBox(height: Spacing.xl),

          // Step content with fade-through animation
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return FadeThroughTransition(
                  animation: animation,
                  secondaryAnimation: ReverseAnimation(animation),
                  child: child,
                );
              },
              child: KeyedSubtree(
                key: ValueKey(_currentStep),
                child: switch (_currentStep) {
                  0 => _buildDurationStep(isDark),
                  1 => _buildEnergyStep(isDark),
                  2 => _buildSuggestionsStep(isDark),
                  _ => const SizedBox.shrink(),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 1: Duration Selection ──────────────────────────────

  Widget _buildDurationStep(bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'How long do you want to focus?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: Spacing.xl),

        // Preset chips
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          alignment: WrapAlignment.center,
          children: List.generate(_presets.length, (i) {
            final preset = _presets[i];
            final isSelected = !_useCustomDuration && _selectedDuration == preset;
            return ChoiceChip(
              label: Text(_presetLabels[i]),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _useCustomDuration = false;
                  _selectedDuration = preset;
                });
              },
              selectedColor: AppColors.warmAmber.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.warmAmber
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppColors.warmAmber
                    : (isDark ? AppColors.darkBorder : AppColors.border),
              ),
            );
          }),
        ),
        const SizedBox(height: Spacing.xl),

        // Custom slider
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Custom: ',
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
            SizedBox(
              width: 200,
              child: Slider(
                value: _customSliderValue,
                min: 5,
                max: 180,
                divisions: 35, // 5-minute snaps
                activeColor: AppColors.warmAmber,
                label: '${_customSliderValue.round()}m',
                onChanged: (value) {
                  setState(() {
                    _customSliderValue = value;
                    _selectedDuration = value.round();
                    _useCustomDuration = true;
                  });
                },
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '${_customSliderValue.round()}m',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _useCustomDuration
                      ? AppColors.warmAmber
                      : (isDark
                          ? AppColors.darkTextHint
                          : AppColors.textHint),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.xxl),

        // Next button
        FilledButton(
          onPressed: _next,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.warmAmber,
            foregroundColor: AppColors.surface,
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.xxl,
              vertical: Spacing.md,
            ),
          ),
          child: const Text('Next'),
        ),
      ],
    );
  }

  // ── Step 2: Energy Level ──────────────────────────────────

  Widget _buildEnergyStep(bool isDark) {
    const energyOptions = [
      ('high', 'High', Icons.bolt_rounded, AppColors.energyHigh),
      ('medium', 'Medium', Icons.bolt_rounded, AppColors.energyMedium),
      ('low', 'Low', Icons.bolt_rounded, AppColors.energyLow),
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "What's your energy level right now?",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: Spacing.xl),

        // Energy cards
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: energyOptions.map((option) {
            final (value, label, icon, color) = option;
            final isSelected = _selectedEnergy == value;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
              child: GestureDetector(
                onTap: () => setState(() => _selectedEnergy = value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 100,
                  padding: const EdgeInsets.symmetric(
                    vertical: Spacing.lg,
                    horizontal: Spacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.15)
                        : (isDark
                            ? AppColors.darkSurface
                            : AppColors.surface),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? color
                          : (isDark
                              ? AppColors.darkBorder
                              : AppColors.border),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: color, size: 28),
                      const SizedBox(height: Spacing.sm),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected
                              ? color
                              : (isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: Spacing.xxl),

        // Back and Next buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: _back,
              style: TextButton.styleFrom(
                foregroundColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.xl,
                  vertical: Spacing.md,
                ),
              ),
              child: const Text('Back'),
            ),
            const SizedBox(width: Spacing.md),
            FilledButton(
              onPressed: _next,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.warmAmber,
                foregroundColor: AppColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.xxl,
                  vertical: Spacing.md,
                ),
              ),
              child: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }

  // ── Step 3: Task Suggestions ──────────────────────────────

  Widget _buildSuggestionsStep(bool isDark) {
    final suggestions = ref.watch(focusSuggestionsProvider);

    // Filter out skipped suggestions.
    final available = <MapEntry<int, SuggestedTask>>[];
    for (var i = 0; i < suggestions.length; i++) {
      if (!_skippedIndices.contains(i)) {
        available.add(MapEntry(i, suggestions[i]));
      }
    }

    return Column(
      children: [
        Text(
          "Here's what to work on",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: Spacing.xl),

        if (available.isEmpty)
          // No suggestions available
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                  ),
                  const SizedBox(height: Spacing.md),
                  Text(
                    'No tasks match your filters',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: Spacing.xl),
                  FilledButton(
                    onPressed: _startSession,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.warmAmber,
                      foregroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.xxl,
                        vertical: Spacing.md,
                      ),
                    ),
                    child: const Text('Start anyway'),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Top suggestion (recommended)
                  FocusSuggestionCard(
                    suggestion: available.first.value,
                    isRecommended: true,
                    onSelect: () {
                      final task = available.first.value.task;
                      _startSession(
                        taskId: task.id,
                        taskTitle: task.title,
                        estimatedMinutes: task.estimatedMinutes,
                      );
                    },
                    onSkip: () {
                      setState(() {
                        _skippedIndices.add(available.first.key);
                      });
                    },
                  ),
                  // Up to 3 alternatives
                  ...available.skip(1).take(3).map((entry) {
                    return FocusSuggestionCard(
                      suggestion: entry.value,
                      onSelect: () {
                        final task = entry.value.task;
                        _startSession(
                          taskId: task.id,
                          taskTitle: task.title,
                          estimatedMinutes: task.estimatedMinutes,
                        );
                      },
                      onSkip: () {
                        setState(() {
                          _skippedIndices.add(entry.key);
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          ),

        const SizedBox(height: Spacing.md),

        // Back button
        Padding(
          padding: const EdgeInsets.only(bottom: Spacing.lg),
          child: TextButton(
            onPressed: _back,
            style: TextButton.styleFrom(
              foregroundColor: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.xl,
                vertical: Spacing.md,
              ),
            ),
            child: const Text('Back'),
          ),
        ),
      ],
    );
  }
}
