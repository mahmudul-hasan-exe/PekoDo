import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/editorial_character.dart';
import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import 'minimal_bottom_sheet.dart';

/// 1-line daily reflection sheet opened by the Journaling character mode.
Future<void> showDailyJournalSheet(
  BuildContext context,
  TodoStore store, {
  DateTime? date,
}) {
  final targetDate = date ?? DateTime.now();
  final controller = TextEditingController(
    text: store.reflectionForDate(targetDate) ?? '',
  );
  final isBangla = store.isBangla;

  return showMinimalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

      return MinimalBottomSheetShell(
        title: isBangla ? 'আজকের ১ লাইনের নোট' : 'Daily 1-Line Reflection',
        closeLabel: store.tr.cancelAction,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Image.asset(
                EditorialCharacter.journaling.assetFor(isDark: isDark),
                width: 112,
                height: 112,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isBangla
                  ? 'আজকের দিন বা কাজ সম্পর্কে আপনার একটি ছোট ভাবনা লিখে রাখুন—এটি আপনার গল্পের অধ্যায়ে যুক্ত হবে।'
                  : 'Jot down one calm thought about today—it is saved to your Story Chapters.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              maxLines: 3,
              maxLength: 160,
              autofocus: true,
              decoration: InputDecoration(
                hintText: isBangla
                    ? 'যেমন: আজ গুরুত্বপূর্ণ কাজটি শান্তভাবে শেষ করেছি...'
                    : 'e.g. Finished deep work calmly without rushing...',
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                store.saveDailyReflection(controller.text, date: targetDate);
                Navigator.of(ctx).pop();
              },
              child: Text(isBangla ? 'নোট সংরক্ষণ করুন' : 'Save Reflection'),
            ),
          ],
        ),
      );
    },
  );
}

/// 2-minute guided monochrome breathing break opened by Coffee Break mode.
Future<void> showBreathingBreakSheet(
  BuildContext context, {
  required bool isBangla,
}) {
  return showMinimalBottomSheet<void>(
    context: context,
    builder: (_) => _BreathingBreakContent(isBangla: isBangla),
  );
}

class _BreathingBreakContent extends StatefulWidget {
  final bool isBangla;

  const _BreathingBreakContent({required this.isBangla});

  @override
  State<_BreathingBreakContent> createState() => _BreathingBreakContentState();
}

class _BreathingBreakContentState extends State<_BreathingBreakContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathController;
  Timer? _countdown;
  int _secondsLeft = 120;
  bool _running = true;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _startTicker();
  }

  void _startTicker() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_running || !mounted) return;
      if (_secondsLeft <= 1) {
        setState(() {
          _secondsLeft = 0;
          _running = false;
        });
        _breathController.stop();
        _countdown?.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() {
      _running = !_running;
      if (_running) {
        if (_secondsLeft == 0) _secondsLeft = 120;
        _breathController.repeat();
        _startTicker();
      } else {
        _breathController.stop();
      }
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _breathController.dispose();
    super.dispose();
  }

  String _phaseLabel(double t) {
    if (t < 1 / 3) {
      return widget.isBangla ? 'ধীরে শ্বাস নিন' : 'Inhale slowly';
    } else if (t < 2 / 3) {
      return widget.isBangla ? 'ধরে রাখুন' : 'Hold gently';
    }
    return widget.isBangla ? 'শ্বাস ছাড়ুন' : 'Exhale calmly';
  }

  double _circleScale(double t) {
    if (t < 1 / 3) {
      return 0.72 + 0.28 * Curves.easeInOut.transform(t * 3);
    } else if (t < 2 / 3) {
      return 1.0;
    }
    return 1.0 - 0.28 * Curves.easeInOut.transform((t - 2 / 3) * 3);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');
    final timeStr = widget.isBangla
        ? _toBanglaDigits('$mins:$secs')
        : '$mins:$secs';

    return MinimalBottomSheetShell(
      title: widget.isBangla ? '২ মিনিটের শ্বাস বিরতি' : '2-Minute Calm Break',
      closeLabel: widget.isBangla ? 'বন্ধ' : 'Close',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _breathController,
            builder: (context, _) {
              final t = _breathController.value;
              final scale = _circleScale(t);
              return Column(
                children: [
                  SizedBox(
                    width: 156,
                    height: 156,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 146,
                            height: 146,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                              color: theme.colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                        Image.asset(
                          EditorialCharacter.celebration
                              .assetFor(isDark: isDark),
                          width: 96,
                          height: 96,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _phaseLabel(t),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            timeStr,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: muted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _toggle,
              child: Text(
                _running
                    ? (widget.isBangla ? 'বিরতি দিন' : 'Pause')
                    : (widget.isBangla ? 'চালু করুন' : 'Resume'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Daily Streak & Growing Habit sheet opened by the Plant Lover character mode.
Future<void> showStreakGardenSheet(BuildContext context, TodoStore store) {
  final isBangla = store.isBangla;
  final tr = store.tr;
  final streak = store.currentStreakDays;
  final completedTotal = store.tasks.where((t) => t.isCompleted).length;
  final focusSessions = store.focusCompletedSessions;
  final growthScore = streak * 2 + completedTotal + focusSessions;
  final stageIndex = growthScore >= 20
      ? 4
      : growthScore >= 12
          ? 3
          : growthScore >= 6
              ? 2
              : growthScore >= 2
                  ? 1
                  : 0;

  final stageNames = isBangla
      ? const ['বীজ', 'অঙ্কুর', 'চারা', 'পাতা', 'পরিপূর্ণ']
      : const ['Seed', 'Sprout', 'Sapling', 'Leafy', 'Full Bloom'];

  return showMinimalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

      return MinimalBottomSheetShell(
        title: isBangla ? 'ধারাবাহিকতার বাগান' : 'Habit Streak Garden',
        closeLabel: isBangla ? 'বন্ধ' : 'Close',
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              EditorialCharacter.plantCare.assetFor(isDark: isDark),
              width: 132,
              height: 132,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(height: 8),
            Text(
              isBangla
                  ? 'বর্তমান ধাপ: ${stageNames[stageIndex]}'
                  : 'Current Stage: ${stageNames[stageIndex]}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(5, (i) {
                final active = i <= stageIndex;
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i < 4 ? 6 : 0),
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: active
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _SheetMetric(
                      value: tr.digits(streak),
                      label: isBangla ? 'দিনের স্ট্রিক' : 'Day Streak',
                      muted: muted,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: theme.dividerColor,
                  ),
                  Expanded(
                    child: _SheetMetric(
                      value: tr.digits(completedTotal),
                      label: isBangla ? 'সম্পন্ন কাজ' : 'Tasks Done',
                      muted: muted,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: theme.dividerColor,
                  ),
                  Expanded(
                    child: _SheetMetric(
                      value: tr.digits(focusSessions),
                      label: isBangla ? 'ফোকাস সেশন' : 'Focus',
                      muted: muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _SheetMetric extends StatelessWidget {
  final String value;
  final String label;
  final Color muted;

  const _SheetMetric({
    required this.value,
    required this.label,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: muted,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

String _toBanglaDigits(String input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  var out = input;
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(en[i], bn[i]);
  }
  return out;
}
