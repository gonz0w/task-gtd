import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/clarify/presentation/providers/clarify_providers.dart';
import 'package:task_gtd/features/clarify/presentation/widgets/inbox_zero_celebration.dart';
import 'package:task_gtd/features/clarify/presentation/widgets/routing_bar.dart';
import 'package:task_gtd/features/clarify/presentation/widgets/triage_card.dart';

/// The GTD Inbox clarify/triage page.
///
/// Per CONTEXT.md: "The Clarify step must be explicit, not implicit — this
/// is what separates a GTD app from a todo list."
///
/// Displays inbox items one-at-a-time as [TriageCard] widgets with a
/// [RoutingBar] below for routing to GTD destinations. Items are processed
/// reactively — when an item is routed, the stream updates and the next
/// item appears automatically.
///
/// Shows [InboxZeroCelebration] when all items have been processed.
class ClarifyPage extends ConsumerStatefulWidget {
  const ClarifyPage({super.key});

  @override
  ConsumerState<ClarifyPage> createState() => _ClarifyPageState();
}

class _ClarifyPageState extends ConsumerState<ClarifyPage> {
  /// Key to force re-animation of the triage card on item change.
  Key _cardKey = UniqueKey();

  void _onRouted() {
    // Force a new animation key for the next card
    setState(() => _cardKey = UniqueKey());
  }

  @override
  Widget build(BuildContext context) {
    final inboxAsync = ref.watch(inboxTasksProvider);

    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: inboxAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, _) => Center(
          child: Text(
            'Error loading inbox: $error',
            style: const TextStyle(color: AppColors.overdue),
          ),
        ),
        data: (tasks) {
          // Inbox Zero celebration
          if (tasks.isEmpty) {
            return const InboxZeroCelebration();
          }

          final currentTask = tasks.first;

          return Column(
            children: [
              // ── Header with count and skip ──────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.xl,
                  vertical: Spacing.lg,
                ),
                child: Row(
                  children: [
                    // Inbox count badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md,
                        vertical: Spacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${tasks.length} item${tasks.length == 1 ? '' : 's'} remaining',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Skip / Later button
                    TextButton.icon(
                      onPressed: () async {
                        await ref
                            .read(clarifyMutationsProvider.notifier)
                            .skipItem(currentTask.id);
                        _onRouted();
                      },
                      icon: const Icon(Icons.skip_next_rounded, size: 18),
                      label: const Text('Skip'),
                      style: TextButton.styleFrom(
                        foregroundColor: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Triage card with animation ─────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Animated triage card
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.05),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: TriageCard(
                          key: ValueKey(currentTask.id),
                          task: currentTask,
                        ),
                      ),

                      const SizedBox(height: Spacing.xxl),

                      // Routing bar
                      RoutingBar(
                        key: _cardKey,
                        taskId: currentTask.id,
                        onRouted: _onRouted,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: Spacing.xl),
            ],
          );
        },
      ),
    );
  }
}
