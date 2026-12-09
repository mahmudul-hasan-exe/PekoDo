import 'package:material_ui/material_ui.dart';

import '../models/todo_models.dart';
import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';
import '../widgets/editorial_home_illustration.dart';
import '../widgets/minimal_confirm_dialog.dart';
import '../widgets/minimal_pill.dart';
import '../widgets/task_row.dart';
import '../widgets/task_sheets.dart';

class BoardsScreen extends StatefulWidget {
  final TodoStore store;

  const BoardsScreen({super.key, required this.store});

  @override
  State<BoardsScreen> createState() => _BoardsScreenState();
}

class _BoardsScreenState extends State<BoardsScreen> {
  TodoCategory? _selectedCategory;
  String? _selectedCustomCategoryId;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final tr = store.tr;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final subtle = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;

    final customCategories = store.customCategories;
    if (_selectedCustomCategoryId != null &&
        store.customCategoryById(_selectedCustomCategoryId) == null) {
      _selectedCustomCategoryId = null;
    }

    final isAllSelected =
        _selectedCategory == null && _selectedCustomCategoryId == null;

    final List<TodoItem> filteredTasks;
    if (_selectedCustomCategoryId != null) {
      filteredTasks = store.tasksForCustomCategory(_selectedCustomCategoryId!);
    } else if (_selectedCategory != null) {
      filteredTasks = store.tasksForCategory(_selectedCategory!);
    } else {
      filteredTasks = store.tasks;
    }

    final pendingInView = filteredTasks.where((t) => !t.isCompleted).length;
    final categoryCountInView = isAllSelected
        ? TodoCategory.values.length + customCategories.length
        : 1;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
        // Top MinimalPill filter strip + add category + add task
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    MinimalPill(
                      label: tr.filterAll,
                      active: isAllSelected,
                      onTap: () => setState(() {
                        _selectedCategory = null;
                        _selectedCustomCategoryId = null;
                      }),
                    ),
                    for (final cat in TodoCategory.values) ...[
                      const SizedBox(width: 8),
                      MinimalPill(
                        label: cat.label(tr),
                        colorDot: cat.accentTint(isDark),
                        active: _selectedCustomCategoryId == null &&
                            _selectedCategory == cat,
                        onTap: () => setState(() {
                          _selectedCategory = cat;
                          _selectedCustomCategoryId = null;
                        }),
                      ),
                    ],
                    for (final custom in customCategories) ...[
                      const SizedBox(width: 8),
                      MinimalPill(
                        label: custom.name,
                        colorDot: custom.accentTint(isDark),
                        active: _selectedCustomCategoryId == custom.id,
                        onTap: () => setState(() {
                          _selectedCustomCategoryId = custom.id;
                          _selectedCategory = null;
                        }),
                      ),
                    ],
                    const SizedBox(width: 8),
                    MinimalPill(
                      icon: IconlyLight.plus,
                      label: tr.addCategoryPill,
                      active: false,
                      onTap: () async {
                        final created =
                            await showAddCategorySheet(context, store);
                        if (created != null && mounted) {
                          setState(() {
                            _selectedCustomCategoryId = created.id;
                            _selectedCategory = null;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              onPressed: () => showTaskFormSheet(
                context,
                store,
                initialCategory: _selectedCategory,
                initialCustomCategoryId: _selectedCustomCategoryId,
              ),
              style: IconButton.styleFrom(
                backgroundColor: subtle,
                foregroundColor: theme.colorScheme.onSurface,
              ),
              icon: const Icon(IconlyLight.plus, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Muted count summary line (+ delete action when a custom category is active)
        Row(
          children: [
            Expanded(
              child: Text(
                tr.boardsSummary(categoryCountInView, pendingInView),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (_selectedCustomCategoryId != null)
              IconButton(
                onPressed: () async {
                  if (store.confirmBeforeDelete) {
                    final proceed = await showMinimalConfirmDialog(
                      context: context,
                      title: tr.confirmDeleteCategoryTitle,
                      body: tr.confirmDeleteCategoryBody,
                      confirmLabel: tr.deleteAction,
                      cancelLabel: tr.cancelAction,
                    );
                    if (!proceed || !context.mounted) return;
                  }
                  final id = _selectedCustomCategoryId!;
                  store.deleteCustomCategory(id);
                  setState(() {
                    _selectedCustomCategoryId = null;
                    _selectedCategory = null;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr.snackCategoryDeleted)),
                  );
                },
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  IconlyLight.delete,
                  size: 18,
                  color: AppColors.cautionText,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
              ],
            ),
          ),
        ),

        // Grouped tasks for the active selection (no grid)
        if (filteredTasks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              child: EmptyStateCard(
                icon: IconlyLight.category,
                title: tr.emptyTodayTitle,
                subtitle: tr.emptyTodaySubtitle,
                illustrationAsset: EditorialHomeIllustration.tasksDoneAsset,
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
                    for (var i = 0; i < filteredTasks.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      TaskRow(
                        task: filteredTasks[i],
                        tr: tr,
                        showDate: true,
                        categoryLabelOverride:
                            store.categoryLabelFor(filteredTasks[i]),
                        onToggle: () => store.toggleTask(filteredTasks[i].id),
                        onToggleStar: () =>
                            store.toggleStar(filteredTasks[i].id),
                        onTap: () => showTaskDetailSheet(
                          context,
                          store,
                          filteredTasks[i],
                        ),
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
