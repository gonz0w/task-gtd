import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';
import 'package:task_gtd/features/settings/presentation/widgets/settings_card.dart';

/// The About settings tab.
///
/// Displays app metadata:
/// - App name and version header
/// - Version string
/// - Build number
/// - Open-source licenses (via Flutter's built-in showLicensePage)
/// - Changelog placeholder
/// - Support & feedback placeholder
class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.lg),
      child: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info?.version ?? '...';
          final buildNumber = info?.buildNumber ?? '...';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── App Header ──────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.warmAmber,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: Spacing.md),
                    Text(
                      'TaskGTD',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      'Version $version ($buildNumber)',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Spacing.xxl),

              // ── Info Rows ───────────────────────────────────
              SettingCard(
                label: 'Version',
                subtitle: version,
                control: const SizedBox.shrink(),
              ),
              SettingCard(
                label: 'Build',
                subtitle: buildNumber,
                control: const SizedBox.shrink(),
              ),
              _TappableSettingCard(
                label: 'Changelog',
                subtitle: 'View recent changes',
                onTap: () {
                  // Placeholder — no changelog URL yet
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Changelog coming soon'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              _TappableSettingCard(
                label: 'Open-Source Licenses',
                subtitle: 'View third-party library licenses',
                onTap: () {
                  showLicensePage(
                    context: context,
                    applicationName: 'TaskGTD',
                    applicationVersion: version,
                    applicationIcon: Padding(
                      padding: const EdgeInsets.all(Spacing.md),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.warmAmber,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.check_circle_outline_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  );
                },
              ),
              _TappableSettingCard(
                label: 'Support & Feedback',
                subtitle: 'Report issues or suggest features',
                onTap: () {
                  // Placeholder — no support URL yet
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Support page coming soon'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),

              const SizedBox(height: Spacing.xxl),

              // ── Footer ─────────────────────────────────────
              Center(
                child: Text(
                  'Made with care for getting things done.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.darkTextHint
                        : AppColors.textHint,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A tappable variant of SettingCard that shows a chevron and responds
/// to taps on the entire row.
class _TappableSettingCard extends StatelessWidget {
  const _TappableSettingCard({
    required this.label,
    this.subtitle,
    required this.onTap,
  });

  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: Spacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.md,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: Spacing.xs),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color
                            ?.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Spacing.md),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: isDark
                  ? AppColors.darkTextHint
                  : AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
