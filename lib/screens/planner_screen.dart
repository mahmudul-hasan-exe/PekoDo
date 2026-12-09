import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/editorial_character.dart';
import '../models/todo_models.dart';
import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';
import '../widgets/character_mode_sheets.dart';
import '../widgets/focus_duration_dialog.dart';
import '../widgets/focus_face_buddy.dart';
import '../widgets/minimal_pill.dart';
import '../widgets/task_row.dart';
import '../widgets/task_sheets.dart';

class PlannerScreen extends StatefulWidget {
  final TodoStore store;

  const PlannerScreen({super.key, required this.store});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TodoItem> _selectTasks(TodoStore store, PlannerSubView subView) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final q = _query.trim().toLowerCase();

    Iterable<TodoItem> base;
    switch (subView) {
      case PlannerSubView.timer:
      case PlannerSubView.journey:
      case PlannerSubView.farm:
        return const [];
      case PlannerSubView.schedule:
        base = store.tasks.where((t) => !t.isCompleted);
        break;
      case PlannerSubView.upcoming:
        base = store.tasks.where((t) {
          final d = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
          return !t.isCompleted && d.isAfter(today);
        });
        break;
      case PlannerSubView.archive:
        base = store.tasks.where((t) => t.isCompleted);
        break;
    }

    final filtered = base.where((t) {
      if (q.isEmpty) return true;
      return t.titleEn.toLowerCase().contains(q) ||
          t.titleBn.toLowerCase().contains(q) ||
          t.notesEn.toLowerCase().contains(q) ||
          t.notesBn.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) {
      final dateCmp = a.dueDate.compareTo(b.dueDate);
      if (dateCmp != 0) return dateCmp;
      final aMins = (a.dueHour ?? 23) * 60 + (a.dueMinute ?? 59);
      final bMins = (b.dueHour ?? 23) * 60 + (b.dueMinute ?? 59);
      return aMins.compareTo(bMins);
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final tr = store.tr;
    final subView = store.plannerSubView;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final tasks = _selectTasks(store, subView);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top horizontal MinimalPill sub-view switcher
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      MinimalPill(
                        label: tr.viewTimer,
                        active: subView == PlannerSubView.timer ||
                            subView == PlannerSubView.farm,
                        onTap: () =>
                            store.setPlannerSubView(PlannerSubView.timer),
                      ),
                      const SizedBox(width: 8),
                      MinimalPill(
                        label: store.isBangla ? 'গল্প' : 'Journey',
                        active: subView == PlannerSubView.journey,
                        onTap: () =>
                            store.setPlannerSubView(PlannerSubView.journey),
                      ),
                      const SizedBox(width: 8),
                      MinimalPill(
                        label: tr.viewSchedule,
                        active: subView == PlannerSubView.schedule,
                        onTap: () =>
                            store.setPlannerSubView(PlannerSubView.schedule),
                      ),
                      const SizedBox(width: 8),
                      MinimalPill(
                        label: tr.viewUpcoming,
                        active: subView == PlannerSubView.upcoming,
                        onTap: () =>
                            store.setPlannerSubView(PlannerSubView.upcoming),
                      ),
                      const SizedBox(width: 8),
                      MinimalPill(
                        label: tr.viewArchive,
                        active: subView == PlannerSubView.archive,
                        onTap: () =>
                            store.setPlannerSubView(PlannerSubView.archive),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (subView != PlannerSubView.timer &&
                    subView != PlannerSubView.journey &&
                    subView != PlannerSubView.farm) ...[
                  // Borderless subtle-fill search bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _query = val),
                    decoration: InputDecoration(
                      hintText: tr.searchHint,
                      prefixIcon: Icon(
                        IconlyLight.search,
                        size: 19,
                        color: muted,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: Icon(
                                IconlyLight.close_square,
                                size: 18,
                                color: muted,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ),

        if (subView == PlannerSubView.timer || subView == PlannerSubView.farm)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverToBoxAdapter(child: _FocusTimerView(store: store)),
          )
        else if (subView == PlannerSubView.journey)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverToBoxAdapter(child: _JourneyView(store: store)),
          )
        else if (tasks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              child: _buildEmptyState(tr, subView),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverToBoxAdapter(
              child: Card(
                child: Column(
                  children: [
                    for (var i = 0; i < tasks.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      TaskRow(
                        task: tasks[i],
                        tr: tr,
                        showDate: true,
                        categoryLabelOverride: store.categoryLabelFor(tasks[i]),
                        onToggle: () => store.toggleTask(tasks[i].id),
                        onToggleStar: () => store.toggleStar(tasks[i].id),
                        onTap: () =>
                            showTaskDetailSheet(context, store, tasks[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(AppStrings tr, PlannerSubView subView) {
    if (_query.trim().isNotEmpty) {
      return EmptyStateCard(
        icon: IconlyLight.search,
        title: tr.noSearchMatches,
        subtitle: tr.emptyTodaySubtitle,
      );
    }
    switch (subView) {
      case PlannerSubView.timer:
      case PlannerSubView.journey:
      case PlannerSubView.farm:
        return const SizedBox.shrink();
      case PlannerSubView.schedule:
        return EmptyStateCard(
          icon: IconlyLight.calendar,
          title: tr.emptyTodayTitle,
          subtitle: tr.emptyTodaySubtitle,
        );
      case PlannerSubView.upcoming:
        return EmptyStateCard(
          icon: IconlyLight.time_circle,
          title: tr.emptyUpcomingTitle,
          subtitle: tr.emptyUpcomingSubtitle,
        );
      case PlannerSubView.archive:
        return EmptyStateCard(
          icon: IconlyLight.tick_square,
          title: tr.emptyCompletedTitle,
          subtitle: tr.emptyCompletedSubtitle,
        );
    }
  }
}

class _FocusTimerView extends StatelessWidget {
  final TodoStore store;

  const _FocusTimerView({required this.store});

  static const List<int> _presetMinutes = [15, 25, 45, 60];

  @override
  Widget build(BuildContext context) {
    final tr = store.tr;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final progress = store.focusProgress;
    final percent = (progress * 100).round();
    final linkedTask = store.focusedTask;
    final pendingTasks = store.tasks
        .where((t) => !t.isCompleted)
        .take(6)
        .toList();

    final String primaryLabel;
    if (store.focusIsRunning) {
      primaryLabel = tr.focusPauseCta;
    } else if (store.focusIsComplete) {
      primaryLabel = tr.focusNewSessionCta;
    } else if (store.focusElapsedSeconds > 0) {
      primaryLabel = tr.focusResumeCta;
    } else {
      primaryLabel = tr.focusStartCta;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Borderless Focus Timer Hero Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
              children: [
                FocusFaceBuddy(
                  progress: progress,
                  isRunning: store.focusIsRunning,
                  isComplete: store.focusIsComplete,
                  isBangla: store.isBangla,
                ),
                const SizedBox(height: 8),
                Text(
                  tr.formatCountdown(store.focusRemainingSeconds),
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  linkedTask != null
                      ? linkedTask.title(store.isBangla)
                      : tr.focusFreeSession,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _TimerMetric(
                          value: tr.formatCountdown(store.focusElapsedSeconds),
                          label: tr.focusMetricElapsed,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: theme.dividerColor,
                      ),
                      Expanded(
                        child: _TimerMetric(
                          value: '${tr.digits(percent)}%',
                          label: tr.metricRate,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: theme.dividerColor,
                      ),
                      Expanded(
                        child: _TimerMetric(
                          value: tr.digits(store.focusCompletedSessions),
                          label: tr.focusMetricSessions,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Duration Preset MinimalPills + Custom (single horizontal row)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final mins in _presetMinutes) ...[
                        MinimalPill(
                          label: tr.focusMinutesChip(mins),
                          active: store.focusDurationMinutes == mins,
                          onTap: () => store.selectFocusMinutes(mins),
                        ),
                        const SizedBox(width: 8),
                      ],
                      MinimalPill(
                        icon: IconlyLight.time_circle,
                        label: !_presetMinutes
                                .contains(store.focusDurationMinutes)
                            ? tr.focusMinutesChip(store.focusDurationMinutes)
                            : tr.focusCustomChip,
                        active: !_presetMinutes.contains(
                          store.focusDurationMinutes,
                        ),
                        onTap: () => showFocusDurationDialog(context, store),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Primary & Secondary controls
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () {
                          if (store.focusIsRunning) {
                            store.pauseFocusTimer();
                          } else {
                            store.startFocusTimer();
                          }
                        },
                        child: Text(primaryLabel),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: store.resetFocusTimer,
                        child: Text(tr.focusResetCta),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ),
        const SizedBox(height: 20),

        // Task Selector Strip for Linking Study / Work Tasks
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Text(
            tr.focusLinkedTaskLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              color: muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              MinimalPill(
                label: tr.focusFreeSession,
                active: store.focusedTaskId == null,
                onTap: () => store.selectFocusTask(null),
              ),
              for (final task in pendingTasks) ...[
                const SizedBox(width: 8),
                MinimalPill(
                  label: task.title(store.isBangla),
                  colorDot:
                      store
                          .customCategoryById(task.customCategoryId)
                          ?.accentTint(isDark) ??
                      task.category.accentTint(isDark),
                  active: store.focusedTaskId == task.id,
                  onTap: () => store.selectFocusTask(task.id),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _JourneyView extends StatelessWidget {
  final TodoStore store;

  const _JourneyView({required this.store});

  @override
  Widget build(BuildContext context) {
    final tr = store.tr;
    final isBangla = store.isBangla;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final chapters = store.storyChapters;
    final todayKey = TodoStore.dateKeyOf(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _TimerMetric(
                  value: tr.digits(store.currentStreakDays),
                  label: isBangla ? 'ধারাবাহিকতা' : 'Streak',
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: theme.dividerColor,
              ),
              Expanded(
                child: _TimerMetric(
                  value: tr.digits(chapters.length),
                  label: isBangla ? 'অধ্যায়' : 'Chapters',
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: theme.dividerColor,
              ),
              Expanded(
                child: _TimerMetric(
                  value: tr.digits(store.focusCompletedSessions),
                  label: isBangla ? 'ফোকাস' : 'Focus',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < chapters.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _StoryChapterCard(
            chapter: chapters[i],
            isToday: chapters[i].dateKey == todayKey,
            isBangla: isBangla,
            tr: tr,
            muted: muted,
            isDark: isDark,
            onWriteNote: () => showDailyJournalSheet(
              context,
              store,
              date: chapters[i].date,
            ),
          ),
        ],
      ],
    );
  }
}

class _StoryChapterCard extends StatelessWidget {
  final DailyStoryChapter chapter;
  final bool isToday;
  final bool isBangla;
  final AppStrings tr;
  final Color muted;
  final bool isDark;
  final VoidCallback onWriteNote;

  const _StoryChapterCard({
    required this.chapter,
    required this.isToday,
    required this.isBangla,
    required this.tr,
    required this.muted,
    required this.isDark,
    required this.onWriteNote,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chapterTitle = isBangla
        ? 'অধ্যায় ${tr.digits(chapter.chapterNumber)}'
        : 'Chapter ${chapter.chapterNumber}';
    final summary = isBangla
        ? '${tr.digits(chapter.completedTasks)}/${tr.digits(chapter.totalTasks)} কাজ · ${tr.digits(chapter.focusSessions)} ফোকাস'
        : '${chapter.completedTasks}/${chapter.totalTasks} tasks · ${chapter.focusSessions} focus';
    final reflection = chapter.reflection?.trim();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    chapterTitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr.formatShortDate(chapter.date),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ),
                if (isToday)
                  TextButton(
                    onPressed: onWriteNote,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      reflection != null && reflection.isNotEmpty
                          ? (isBangla ? 'নোট সম্পাদনা' : 'Edit Note')
                          : (isBangla ? 'নোট লিখুন' : 'Write Note'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBg : AppColors.lightBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    chapter.character.assetFor(isDark: isDark),
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.character.label(isBangla),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        summary,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                      if (reflection != null && reflection.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '“$reflection”',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerMetric extends StatelessWidget {
  final String value;
  final String label;

  const _TimerMetric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: muted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
