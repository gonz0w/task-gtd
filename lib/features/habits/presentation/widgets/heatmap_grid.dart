import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/colors.dart';

/// Completion type for a single date cell in the heatmap.
enum CompletionType { completed, skipped, missed }

/// GitHub-style contribution heatmap built with [CustomPainter].
///
/// Columns are weeks (left = oldest, right = most recent), rows are
/// days (top = Monday, bottom = Sunday). Cell colors use the warm
/// palette from [AppColors].
class HeatmapGrid extends StatelessWidget {
  const HeatmapGrid({
    required this.completions,
    super.key,
    this.weeks = 16,
    this.cellSize = 14,
    this.cellSpacing = 3,
    this.onCellTap,
  });

  /// Date-only keys mapped to their completion state.
  final Map<DateTime, CompletionType> completions;

  /// Number of weeks to display (default 16 = ~4 months).
  final int weeks;

  /// Size of each cell square in logical pixels.
  final double cellSize;

  /// Spacing between cells.
  final double cellSpacing;

  /// Called when the user taps a cell, with the cell's date.
  final ValueChanged<DateTime>? onCellTap;

  // Layout constants
  static const double _dayLabelWidth = 20;
  static const double _monthLabelHeight = 18;

  @override
  Widget build(BuildContext context) {
    final gridWidth =
        weeks * (cellSize + cellSpacing) + _dayLabelWidth;
    final gridHeight =
        7 * (cellSize + cellSpacing) + _monthLabelHeight;

    return GestureDetector(
      onTapUp: onCellTap != null
          ? (details) => _handleTap(details.localPosition)
          : null,
      child: CustomPaint(
        size: Size(gridWidth, gridHeight),
        painter: _HeatmapPainter(
          completions: completions,
          weeks: weeks,
          cellSize: cellSize,
          cellSpacing: cellSpacing,
          isDark: AppColors.isDark(context),
        ),
      ),
    );
  }

  void _handleTap(Offset localPosition) {
    // Offset for day labels
    final x = localPosition.dx - _dayLabelWidth;
    final y = localPosition.dy;

    if (x < 0 || y < 0) return;

    final col = (x / (cellSize + cellSpacing)).floor();
    final row = (y / (cellSize + cellSpacing)).floor();

    if (col < 0 || col >= weeks || row < 0 || row >= 7) return;

    final today = _dateOnly(DateTime.now());
    // Find the Monday of the most recent week column
    final currentWeekMonday =
        today.subtract(Duration(days: today.weekday - 1));
    // Column 0 is (weeks-1) weeks ago, column (weeks-1) is this week
    final weekMonday = currentWeekMonday
        .subtract(Duration(days: (weeks - 1 - col) * 7));
    final cellDate = weekMonday.add(Duration(days: row));

    // Don't fire for future dates
    if (cellDate.isAfter(today)) return;

    onCellTap?.call(cellDate);
  }

  static DateTime _dateOnly(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);
}

/// Custom painter that renders the heatmap grid cells, day labels,
/// and month labels.
class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.completions,
    required this.weeks,
    required this.cellSize,
    required this.cellSpacing,
    required this.isDark,
  });

  final Map<DateTime, CompletionType> completions;
  final int weeks;
  final double cellSize;
  final double cellSpacing;
  final bool isDark;

  static const double _dayLabelWidth = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    // Colors based on theme
    final completedColor =
        isDark ? AppColors.warmAmberLight : AppColors.warmAmber;
    final skippedColor = completedColor.withValues(alpha: 0.3);
    final missedColor = isDark
        ? const Color(0xFF2A2725)
        : const Color(0xFFF0EBE5);
    final todayBorderColor =
        isDark ? AppColors.warmAmberLight : AppColors.warmAmberDark;
    final labelColor = isDark
        ? AppColors.darkTextHint
        : AppColors.textHint;

    final cellStep = cellSize + cellSpacing;
    const cornerRadius = Radius.circular(2);

    // Find the Monday of the most recent week column
    final currentWeekMonday =
        todayOnly.subtract(Duration(days: todayOnly.weekday - 1));

    // Paint cells
    for (var col = 0; col < weeks; col++) {
      final weekMonday = currentWeekMonday
          .subtract(Duration(days: (weeks - 1 - col) * 7));

      for (var row = 0; row < 7; row++) {
        final cellDate = weekMonday.add(Duration(days: row));

        // Don't render future dates
        if (cellDate.isAfter(todayOnly)) continue;

        final x = _dayLabelWidth + col * cellStep;
        final y = row * cellStep;
        final rect = RRect.fromLTRBR(
          x, y, x + cellSize, y + cellSize, cornerRadius,
        );

        // Determine cell color
        final type = completions[cellDate];
        final Color cellColor;
        if (type == CompletionType.completed) {
          cellColor = completedColor;
        } else if (type == CompletionType.skipped) {
          cellColor = skippedColor;
        } else {
          cellColor = missedColor;
        }

        canvas.drawRRect(rect, Paint()..color = cellColor);

        // Today highlight: 1px border ring
        if (cellDate == todayOnly) {
          final borderPaint = Paint()
            ..color = todayBorderColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5;
          canvas.drawRRect(rect, borderPaint);
        }
      }
    }

    // Day-of-week labels: M, W, F at rows 0, 2, 4
    const dayLabels = ['M', '', 'W', '', 'F', '', ''];
    final labelStyle = TextStyle(
      fontSize: 10,
      color: labelColor,
      fontWeight: FontWeight.w500,
    );
    for (var row = 0; row < 7; row++) {
      if (dayLabels[row].isEmpty) continue;
      final tp = TextPainter(
        text: TextSpan(text: dayLabels[row], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(0, row * cellStep + (cellSize - tp.height) / 2),
      );
    }

    // Month labels below the grid
    final monthLabelY = 7 * cellStep + 2;
    var lastMonth = -1;
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    for (var col = 0; col < weeks; col++) {
      final weekMonday = currentWeekMonday
          .subtract(Duration(days: (weeks - 1 - col) * 7));
      final month = weekMonday.month;

      if (month != lastMonth) {
        lastMonth = month;
        TextPainter(
          text: TextSpan(
            text: monthNames[month - 1],
            style: labelStyle,
          ),
          textDirection: TextDirection.ltr,
        )
          ..layout()
          ..paint(
            canvas,
            Offset(_dayLabelWidth + col * cellStep, monthLabelY),
          );
      }
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter oldDelegate) {
    return oldDelegate.completions != completions ||
        oldDelegate.weeks != weeks ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.cellSpacing != cellSpacing ||
        oldDelegate.isDark != isDark;
  }
}
