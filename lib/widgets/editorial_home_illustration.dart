import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/editorial_character.dart';
import '../theme/app_theme.dart';
import 'minimal_bottom_sheet.dart';

/// Displays the Notion-style monochrome editorial illustration with a gentle
/// floating motion, optional circular Focus progress arc, and a subtle
/// monochrome ink-sparkle celebration when progress reaches 100%.
class EditorialHomeIllustration extends StatefulWidget {
  static const String homeReaderAsset =
      'assets/illustrations/home_reader_dark.webp';
  static const String focusStudyAsset =
      'assets/illustrations/focus_study_dark.webp';
  static const String tasksDoneAsset =
      'assets/illustrations/tasks_done_dark.webp';

  static String resolveAsset(String asset, {required bool isDark}) {
    if (isDark) return asset;
    for (final c in EditorialCharacter.values) {
      if (asset == c.darkAsset) return c.lightAsset;
    }
    return asset;
  }

  final String assetPath;
  final double progress;
  final double width;
  final double height;
  final bool showProgressArc;
  final bool isRunning;

  const EditorialHomeIllustration({
    super.key,
    this.assetPath = homeReaderAsset,
    this.progress = 0.0,
    this.width = 244,
    this.height = 220,
    this.showProgressArc = false,
    this.isRunning = false,
  });

  @override
  State<EditorialHomeIllustration> createState() =>
      _EditorialHomeIllustrationState();
}

class _EditorialHomeIllustrationState extends State<EditorialHomeIllustration>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatOffset;
  late final AnimationController _celebrateController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
    _floatOffset = Tween<double>(begin: -2.2, end: 2.2).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _celebrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didUpdateWidget(covariant EditorialHomeIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress < 1.0 && widget.progress >= 1.0) {
      _celebrateController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _celebrateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? AppColors.darkInk : AppColors.lightInk;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final resolvedAsset = EditorialHomeIllustration.resolveAsset(
      widget.assetPath,
      isDark: isDark,
    );

    return RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (widget.showProgressArc)
              Positioned.fill(
                child: CustomPaint(
                  painter: _FocusArcPainter(
                    progress: widget.progress.clamp(0.0, 1.0),
                    color: ink,
                    trackColor: border.withValues(alpha: isDark ? 0.5 : 0.7),
                  ),
                ),
              ),
            AnimatedBuilder(
              animation: _floatOffset,
              builder: (context, child) {
                final scale = widget.isRunning
                    ? 1.0 + (_floatOffset.value + 2.2) * 0.0045
                    : 1.0;
                return Transform.translate(
                  offset: Offset(0, _floatOffset.value),
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: Image.asset(
                resolvedAsset,
                width: widget.showProgressArc ? widget.width * 0.86 : widget.width,
                height:
                    widget.showProgressArc ? widget.height * 0.86 : widget.height,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                gaplessPlayback: true,
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _celebrateController,
                  builder: (context, _) {
                    if (!_celebrateController.isAnimating) {
                      return const SizedBox.shrink();
                    }
                    return CustomPaint(
                      painter: _InkSparklePainter(
                        t: _celebrateController.value,
                        color: ink,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FocusArcPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  _FocusArcPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.47;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..color = color.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FocusArcPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}

class _InkSparklePainter extends CustomPainter {
  final double t;
  final Color color;

  _InkSparklePainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1.0 - Curves.easeOut.transform(t)).clamp(0.0, 1.0);
    if (alpha <= 0.01) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) * 0.48;
    final paint = Paint()
      ..color = color.withValues(alpha: alpha * 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const count = 8;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 - math.pi / 4;
      final dist = maxR * (0.55 + 0.45 * Curves.easeOutCubic.transform(t));
      final p = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist,
      );
      if (i.isEven) {
        canvas.drawLine(Offset(p.dx - 3, p.dy), Offset(p.dx + 3, p.dy), paint);
        canvas.drawLine(Offset(p.dx, p.dy - 3), Offset(p.dx, p.dy + 3), paint);
      } else {
        canvas.drawCircle(p, 1.8, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _InkSparklePainter old) =>
      old.t != t || old.color != color;
}

/// Interactive subtle editorial whisper pill below the character; tap to cycle.
class EditorialWhisperPill extends StatefulWidget {
  final EditorialCharacter character;
  final bool isBangla;

  const EditorialWhisperPill({
    super.key,
    required this.character,
    required this.isBangla,
  });

  @override
  State<EditorialWhisperPill> createState() => _EditorialWhisperPillState();
}

class _EditorialWhisperPillState extends State<EditorialWhisperPill> {
  int _index = 0;

  @override
  void didUpdateWidget(covariant EditorialWhisperPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.character != widget.character) {
      _index = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final whispers = widget.character.whispers(widget.isBangla);
    final text = whispers[_index % whispers.length];

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _index = (_index + 1) % whispers.length);
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.12),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: Container(
          key: ValueKey('${widget.character.name}_${_index}_${widget.isBangla}'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: border.withValues(alpha: isDark ? 0.55 : 0.75),
              width: 0.75,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                size: 13,
                color: muted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet allowing the user to pick any of the 5 Notion-style
/// editorial characters for Home or Focus, with optional Smart Auto-Mood.
Future<void> showEditorialCharacterPickerSheet({
  required BuildContext context,
  required bool isBangla,
  required EditorialCharacter current,
  required ValueChanged<EditorialCharacter> onSelected,
  bool? autoMood,
  ValueChanged<bool>? onAutoMoodChanged,
}) {
  return showMinimalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
      var localAutoMood = autoMood ?? false;

      return StatefulBuilder(
        builder: (context, setSheetState) {
          return MinimalBottomSheetShell(
            title: isBangla ? 'ক্যারেক্টার বেছে নিন' : 'Choose Your Character',
            closeLabel: isBangla ? 'বাতিল' : 'Cancel',
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBangla
                      ? 'আপনার আজকের কাজের মুডের সাথে মানানসই ইলাস্ট্রেশন বেছে নিন।'
                      : 'Pick an editorial illustration that matches your mood.',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                if (onAutoMoodChanged != null) ...[
                  const SizedBox(height: 12),
                  Material(
                    color: isDark ? AppColors.darkBg : AppColors.lightBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: theme.colorScheme.outline
                            .withValues(alpha: isDark ? 0.45 : 0.5),
                        width: 0.75,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      title: Text(
                        isBangla ? 'স্মার্ট অটো-মুড' : 'Smart Auto-Mood',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        isBangla
                            ? 'কাজের অগ্রগতি অনুযায়ী ক্যারেক্টার নিজেই বদলাবে'
                            : 'Adapts automatically as you complete tasks',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                          fontSize: 11.5,
                        ),
                      ),
                      value: localAutoMood,
                      onChanged: (val) {
                        setSheetState(() => localAutoMood = val);
                        onAutoMoodChanged(val);
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: EditorialCharacter.values.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.90,
                  ),
                  itemBuilder: (context, idx) {
                    final character = EditorialCharacter.values[idx];
                    final selected = !localAutoMood && character == current;
                    return Material(
                      color: isDark ? AppColors.darkBg : AppColors.lightBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline
                                  .withValues(alpha: isDark ? 0.45 : 0.5),
                          width: selected ? 1.5 : 0.75,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          onSelected(character);
                          Navigator.of(ctx).pop();
                        },
                        child: Stack(
                          children: [
                            if (selected)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 14, 10, 10),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      character.assetFor(isDark: isDark),
                                      width: 92,
                                      height: 92,
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.high,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      character.label(isBangla),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      character.tagline(isBangla),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: muted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
