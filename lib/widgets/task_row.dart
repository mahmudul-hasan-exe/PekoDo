import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/todo_models.dart';
import '../theme/app_theme.dart';
import 'editorial_home_illustration.dart';
import '../theme/iconly_icons.dart';

class TaskRow extends StatelessWidget {
  final TodoItem task;
  final AppStrings tr;
  final bool showDate;
  final String? categoryLabelOverride;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback? onToggleStar;

  const TaskRow({
    super.key,
    required this.task,
    required this.tr,
    this.showDate = false,
    this.categoryLabelOverride,
    required this.onToggle,
    required this.onTap,
    this.onToggleStar,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final ink = theme.colorScheme.onSurface;
    final isBangla = tr.isBangla;

    final timeLabel = tr.formatTime(task.dueHour, task.dueMinute);
    final categoryLabel = categoryLabelOverride ?? task.category.label(tr);
    final dateLabel = showDate ? '${tr.formatShortDate(task.dueDate)} · ' : '';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.only(top: 1, right: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 21,
                  height: 21,
                  decoration: BoxDecoration(
                    color: task.isCompleted
                        ? theme.colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: task.isCompleted
                          ? theme.colorScheme.primary
                          : muted.withValues(alpha: 0.65),
                      width: 1.4,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: task.isCompleted
                      ? Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: theme.colorScheme.onPrimary,
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title(isBangla),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: task.isCompleted ? muted : ink,
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                      decorationColor: muted,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        IconlyLight.time_circle,
                        size: 14,
                        color: muted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '$dateLabel$timeLabel · $categoryLabel'
                          '${task.subtasks.isNotEmpty ? ' · ${tr.digits(task.completedSubtaskCount)}/${tr.digits(task.subtasks.length)}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                            color: muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onToggleStar != null || task.isStarred || task.priority == TodoPriority.high)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggleStar,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, top: 2),
                  child: Icon(
                    IconlyLight.star,
                    size: 18,
                    color: task.isStarred
                        ? theme.colorScheme.primary
                        : (task.priority == TodoPriority.high
                            ? AppColors.cautionText
                            : muted.withValues(alpha: 0.45)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? illustrationAsset;
  final double illustrationSize;

  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.illustrationAsset,
    this.illustrationSize = 180,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (illustrationAsset != null)
              Image.asset(
                EditorialHomeIllustration.resolveAsset(
                  illustrationAsset!,
                  isDark: isDark,
                ),
                width: illustrationSize,
                height: illustrationSize,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                gaplessPlayback: true,
              )
            else
              Icon(icon, size: 30, color: muted.withValues(alpha: 0.75)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
