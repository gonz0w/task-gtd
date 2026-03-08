import 'package:flutter/material.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// A slider with snap presets for time-based setting values.
///
/// Features:
/// - Snaps to nearest preset on drag end
/// - Shows tooltip with formatted value while dragging
/// - Optional "None" toggle chip to disable/clear the value
///
/// Per CONTEXT.md: "slider with snap presets", "tooltip shows value on drag
/// only", "'None' option available".
class SettingsSlider extends StatefulWidget {
  const SettingsSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.snapPoints,
    required this.onChanged,
    this.enabled = true,
    this.labelFormatter,
    this.showNoneToggle = false,
    this.isNone = false,
    this.onNoneToggled,
  });

  /// Current slider value (ignored when [isNone] is true).
  final double value;

  /// Minimum slider value.
  final double min;

  /// Maximum slider value.
  final double max;

  /// Snap points the slider should lock to.
  final List<double> snapPoints;

  /// Called with the new value when the slider changes.
  final ValueChanged<double> onChanged;

  /// Whether the slider is interactive.
  final bool enabled;

  /// Formats the current value for the tooltip label.
  final String Function(double)? labelFormatter;

  /// Whether to show a "None" toggle chip.
  final bool showNoneToggle;

  /// Whether the current state is "None" (slider disabled).
  final bool isNone;

  /// Called when the "None" toggle is tapped.
  final VoidCallback? onNoneToggled;

  @override
  State<SettingsSlider> createState() => _SettingsSliderState();
}

class _SettingsSliderState extends State<SettingsSlider> {
  bool _isDragging = false;

  double _snapToNearest(double value) {
    if (widget.snapPoints.isEmpty) return value;
    double closest = widget.snapPoints.first;
    double minDist = (value - closest).abs();
    for (final point in widget.snapPoints) {
      final dist = (value - point).abs();
      if (dist < minDist) {
        minDist = dist;
        closest = point;
      }
    }
    return closest;
  }

  String _formatLabel(double value) {
    if (widget.labelFormatter != null) {
      return widget.labelFormatter!(value);
    }
    return value.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sliderEnabled = widget.enabled && !widget.isNone;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  showValueIndicator: _isDragging
                      ? ShowValueIndicator.always
                      : ShowValueIndicator.never,
                ),
                child: Slider(
                  value: widget.isNone
                      ? widget.min
                      : widget.value.clamp(widget.min, widget.max),
                  min: widget.min,
                  max: widget.max,
                  label: _formatLabel(widget.value),
                  onChanged: sliderEnabled
                      ? (value) {
                          final snapped = _snapToNearest(value);
                          widget.onChanged(snapped);
                        }
                      : null,
                  onChangeStart: sliderEnabled
                      ? (_) => setState(() => _isDragging = true)
                      : null,
                  onChangeEnd: sliderEnabled
                      ? (value) {
                          setState(() => _isDragging = false);
                          final snapped = _snapToNearest(value);
                          widget.onChanged(snapped);
                        }
                      : null,
                ),
              ),
            ),
            if (!widget.isNone)
              SizedBox(
                width: 40,
                child: Text(
                  _formatLabel(widget.value),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
        if (widget.showNoneToggle) ...[
          const SizedBox(height: Spacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              label: const Text('None'),
              selected: widget.isNone,
              onSelected: widget.enabled
                  ? (_) => widget.onNoneToggled?.call()
                  : null,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ],
    );
  }
}
