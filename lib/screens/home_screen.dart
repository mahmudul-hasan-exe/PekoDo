import 'package:material_ui/material_ui.dart';

import '../models/editorial_character.dart';
import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';
import '../widgets/character_mode_sheets.dart';
import '../widgets/editorial_home_illustration.dart';
import '../widgets/minimal_pill.dart';
import '../widgets/task_row.dart';
import '../widgets/task_sheets.dart';

class HomeScreen extends StatefulWidget {
  final TodoStore store;

  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TodayFilter _filter = TodayFilter.all;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final tr = store.tr;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final now = DateTime.now();
    final tasks = store.todayTasks(filter: _filter);
    final total = store.todayTotalCount;
    final completed = store.todayCompletedCount;
    final remaining = store.todayRemainingCount;
    final ratePercent = (store.todayCompletionRate * 100).round();
    final activeCharacter = store.activeTodayCharacter;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
        // Borderless inline context row (no background box, no status dot)
        Row(
          children: [
            Icon(IconlyLight.calendar, size: 18, color: muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr.formatShortDate(now),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Horizontal scrollable MinimalPill filter strip
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              MinimalPill(
                label: tr.filterAll,
                active: _filter == TodayFilter.all,
                onTap: () => setState(() => _filter = TodayFilter.all),
              ),
              const SizedBox(width: 8),
              MinimalPill(
                label: tr.filterPending,
                active: _filter == TodayFilter.pending,
                onTap: () => setState(() => _filter = TodayFilter.pending),
              ),
              const SizedBox(width: 8),
              MinimalPill(
                label: tr.filterCompleted,
                active: _filter == TodayFilter.completed,
                onTap: () => setState(() => _filter = TodayFilter.completed),
              ),
              const SizedBox(width: 8),
              MinimalPill(
                label: tr.filterPriority,
                active: _filter == TodayFilter.priority,
                onTap: () => setState(() => _filter = TodayFilter.priority),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Borderless Centerpiece Hero Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showEditorialCharacterPickerSheet(
                    context: context,
                    isBangla: store.isBangla,
                    current: activeCharacter,
                    onSelected: store.selectTodayCharacter,
                    autoMood: store.autoTodayCharacter,
                    onAutoMoodChanged: store.setAutoTodayCharacter,
                  ),
                  child: EditorialHomeIllustration(
                    assetPath: activeCharacter.darkAsset,
                    progress: store.todayCompletionRate,
                  ),
                ),
                const SizedBox(height: 8),
                EditorialWhisperPill(
                  character: activeCharacter,
                  isBangla: store.isBangla,
                ),
                const SizedBox(height: 8),
                _CharacterActionButton(
                  character: activeCharacter,
                  isBangla: store.isBangla,
                  onTap: () {
                    switch (activeCharacter) {
                      case EditorialCharacter.reader:
                        showTaskFormSheet(context, store);
                        break;
                      case EditorialCharacter.focus:
                      case EditorialCharacter.nightOwl:
                        store.setSelectedTabIndex(2);
                        store.setPlannerSubView(PlannerSubView.timer);
                        break;
                      case EditorialCharacter.celebration:
                      case EditorialCharacter.meditation:
                        showBreathingBreakSheet(
                          context,
                          isBangla: store.isBangla,
                        );
                        break;
                      case EditorialCharacter.journaling:
                      case EditorialCharacter.creative:
                        showDailyJournalSheet(context, store);
                        break;
                      case EditorialCharacter.plantCare:
                        showStreakGardenSheet(context, store);
                        break;
                    }
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  tr.homeGreeting(now),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr.heroHeadline(completed, total),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _HeroMetric(
                          value: tr.digits(completed),
                          label: tr.metricCompleted,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: theme.dividerColor,
                      ),
                      Expanded(
                        child: _HeroMetric(
                          value: tr.digits(remaining),
                          label: tr.metricRemaining,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: theme.dividerColor,
                      ),
                      Expanded(
                        child: _HeroMetric(
                          value: '${tr.digits(ratePercent)}%',
                          label: tr.metricRate,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showTaskFormSheet(context, store),
                    icon: const Icon(IconlyLight.plus, size: 18),
                    label: Text(tr.newTaskCta),
                  ),
                ),
              ],
            ),
        ),
        const SizedBox(height: 20),

        // Secondary tasks section grouped in one Card
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Text(
            tr.sectionTodayTasks,
            style: theme.textTheme.titleSmall?.copyWith(
              color: muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
              ],
            ),
          ),
        ),
        if (tasks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              child: EmptyStateCard(
                icon: IconlyLight.tick_square,
                title: tr.emptyTodayTitle,
                subtitle: tr.emptyTodaySubtitle,
              ),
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
}

class _HeroMetric extends StatelessWidget {
  final String value;
  final String label;

  const _HeroMetric({
    required this.value,
    required this.label,
  });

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

class _CharacterActionButton extends StatelessWidget {
  final EditorialCharacter character;
  final bool isBangla;
  final VoidCallback onTap;

  const _CharacterActionButton({
    required this.character,
    required this.isBangla,
    required this.onTap,
  });

  IconData get _icon => switch (character) {
        EditorialCharacter.reader => IconlyLight.plus,
        EditorialCharacter.focus ||
        EditorialCharacter.nightOwl =>
          Icons.play_arrow_rounded,
        EditorialCharacter.celebration ||
        EditorialCharacter.meditation =>
          Icons.spa_outlined,
        EditorialCharacter.journaling ||
        EditorialCharacter.creative =>
          IconlyLight.edit,
        EditorialCharacter.plantCare => Icons.auto_graph_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: isDark ? 0.55 : 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      icon: Icon(_icon, size: 14),
      label: Text(
        character.actionLabel(isBangla),
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
