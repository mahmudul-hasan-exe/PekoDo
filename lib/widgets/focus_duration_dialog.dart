import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../state/todo_store.dart';
import '../theme/app_theme.dart';

/// Opens a monochrome editorial circular-arc duration picker dialog.
Future<void> showFocusDurationDialog(BuildContext context, TodoStore store) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => _FocusDurationDialogContent(store: store),
  );
}

class _FocusDurationDialogContent extends StatefulWidget {
  final TodoStore store;

  const _FocusDurationDialogContent({required this.store});

  @override
  State<_FocusDurationDialogContent> createState() =>
      _FocusDurationDialogContentState();
}

class _FocusDurationDialogContentState
    extends State<_FocusDurationDialogContent> {
  static const int _minMinutes = 1;
  static const int _maxMinutes = 120;

  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.store.focusDurationMinutes.clamp(_minMinutes, _maxMinutes);
  }

  void _stepMinutes(int delta) {
    setState(() {
      _minutes = (_minutes + delta).clamp(_minMinutes, _maxMinutes);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final tr = widget.store.tr;

    return Dialog(
      elevation: 0,
      backgroundColor: theme.colorScheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: theme.colorScheme.outline
              .withValues(alpha: isDark ? 0.45 : 0.5),
          width: 0.75,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header row
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr.focusCustomSheetTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: tr.cancelAction,
                  child: Material(
                    color: theme.colorScheme.surfaceContainerHighest,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Interactive Circular Arc Dial
            _CircularDurationDial(
              minutes: _minutes,
              minMinutes: _minMinutes,
              maxMinutes: _maxMinutes,
              formattedTime: tr.formatCountdown(_minutes * 60),
              unitLabel: tr.focusMinutesLabel,
              onChanged: (next) => setState(() => _minutes = next),
            ),
            const SizedBox(height: 6),

            // Summary & Fine-tune Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CircleStepButton(
                  icon: Icons.remove_rounded,
                  onTap: () => _stepMinutes(-1),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tr.focusStayForMinutes(_minutes),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _CircleStepButton(
                  icon: Icons.add_rounded,
                  onTap: () => _stepMinutes(1),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Primary CTA
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.store.selectFocusMinutes(_minutes);
                  Navigator.of(context).pop();
                },
                child: Text(tr.focusSetDurationCta),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleStepButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _CircularDurationDial extends StatelessWidget {
  static const double _dialSize = 232.0;
  static const double _startAngle = 3 * math.pi / 4; // 135°
  static const double _sweepAngle = 3 * math.pi / 2; // 270°

  final int minutes;
  final int minMinutes;
  final int maxMinutes;
  final String formattedTime;
  final String unitLabel;
  final ValueChanged<int> onChanged;

  const _CircularDurationDial({
    required this.minutes,
    required this.minMinutes,
    required this.maxMinutes,
    required this.formattedTime,
    required this.unitLabel,
    required this.onChanged,
  });

  void _handleTouch(Offset localPosition) {
    const center = Offset(_dialSize / 2, _dialSize / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    var angle = math.atan2(dy, dx);
    if (angle < 0) angle += 2 * math.pi;

    // Normalize clockwise from _startAngle (135°)
    var relative = angle - _startAngle;
    if (relative < 0) relative += 2 * math.pi;

    double fraction;
    if (relative <= _sweepAngle) {
      fraction = relative / _sweepAngle;
    } else {
      // Bottom dead-zone (90° wide): snap to nearest endpoint
      final deadZone = 2 * math.pi - _sweepAngle;
      fraction = (relative - _sweepAngle) < (deadZone / 2) ? 1.0 : 0.0;
    }

    final mapped =
        minMinutes + (fraction * (maxMinutes - minMinutes)).round();
    onChanged(mapped.clamp(minMinutes, maxMinutes));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final fraction =
        ((minutes - minMinutes) / (maxMinutes - minMinutes)).clamp(0.0, 1.0);

    return SizedBox(
      width: _dialSize,
      height: _dialSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _handleTouch(d.localPosition),
        onPanStart: (d) => _handleTouch(d.localPosition),
        onPanUpdate: (d) => _handleTouch(d.localPosition),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(_dialSize, _dialSize),
              painter: _DurationArcPainter(
                fraction: fraction,
                startAngle: _startAngle,
                sweepAngle: _sweepAngle,
                trackColor: theme.colorScheme.surfaceContainerHighest,
                activeColor: theme.colorScheme.primary,
                surfaceColor: theme.colorScheme.surface,
                outlineColor: theme.colorScheme.outline,
              ),
            ),
            IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formattedTime,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    unitLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: muted,
                      fontWeight: FontWeight.w500,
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

class _DurationArcPainter extends CustomPainter {
  final double fraction;
  final double startAngle;
  final double sweepAngle;
  final Color trackColor;
  final Color activeColor;
  final Color surfaceColor;
  final Color outlineColor;

  _DurationArcPainter({
    required this.fraction,
    required this.startAngle,
    required this.sweepAngle,
    required this.trackColor,
    required this.activeColor,
    required this.surfaceColor,
    required this.outlineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 12.0;
    const inset = 18.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - inset;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track arc
    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    // Active progress arc
    final activeSweep = sweepAngle * fraction;
    if (activeSweep > 0.001) {
      canvas.drawArc(
        rect,
        startAngle,
        activeSweep,
        false,
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }

    // Thumb knob at arc tip
    final thumbAngle = startAngle + activeSweep;
    final thumbCenter = Offset(
      center.dx + radius * math.cos(thumbAngle),
      center.dy + radius * math.sin(thumbAngle),
    );

    canvas.drawCircle(
      thumbCenter,
      14,
      Paint()..color = surfaceColor,
    );
    canvas.drawCircle(
      thumbCenter,
      14,
      Paint()
        ..color = outlineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(
      thumbCenter,
      7,
      Paint()..color = activeColor,
    );
  }

  @override
  bool shouldRepaint(covariant _DurationArcPainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.outlineColor != outlineColor;
  }
}
