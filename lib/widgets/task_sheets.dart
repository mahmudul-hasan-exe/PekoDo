import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/todo_models.dart';
import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';
import 'minimal_bottom_sheet.dart';
import 'minimal_confirm_dialog.dart';
import 'minimal_pill.dart';

Future<void> showTaskDetailSheet(
  BuildContext context,
  TodoStore store,
  TodoItem initialTask,
) {
  return showMinimalBottomSheet<void>(
    context: context,
    builder: (sheetCtx) {
      return AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final task = store.tasks.cast<TodoItem?>().firstWhere(
                (t) => t?.id == initialTask.id,
                orElse: () => null,
              );
          if (task == null) {
            return const SizedBox.shrink();
          }
          return _TaskDetailContent(
            store: store,
            task: task,
          );
        },
      );
    },
  );
}

class _TaskDetailContent extends StatelessWidget {
  final TodoStore store;
  final TodoItem task;

  const _TaskDetailContent({
    required this.store,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final subtle = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;
    final softLine = theme.colorScheme.outline.withValues(
      alpha: isDark ? 0.45 : 0.55,
    );
    final tr = store.tr;
    final isBangla = store.isBangla;

    final notes = task.notes(isBangla).trim();
    final timeStr = tr.formatTime(task.dueHour, task.dueMinute);
    final dateStr = tr.formatShortDate(task.dueDate);

    final customCat = store.customCategoryById(task.customCategoryId);
    final categoryColor =
        customCat?.accentTint(isDark) ?? task.category.accentTint(isDark);

    return MinimalBottomSheetShell(
      title: customCat?.name ?? task.category.label(tr),
      leading: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: categoryColor,
          shape: BoxShape.circle,
        ),
      ),
      headerAction: Semantics(
        button: true,
        child: Material(
          color: theme.colorScheme.surfaceContainerHighest,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: () => store.toggleStar(task.id),
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(
                IconlyLight.star,
                size: 18,
                color: task.isStarred ? theme.colorScheme.primary : muted,
              ),
            ),
          ),
        ),
      ),
      closeLabel: tr.cancelAction,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${task.priority.label(tr)} · $dateStr · $timeStr',
            style: theme.textTheme.bodySmall?.copyWith(
              color: muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            task.title(isBangla),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              decoration:
                  task.isCompleted ? TextDecoration.lineThrough : null,
            ),
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              notes,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: muted,
                height: 1.45,
              ),
            ),
          ],
          if (task.subtasks.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr.fieldSubtasksLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  tr.subtaskProgressLabel(
                    task.completedSubtaskCount,
                    task.subtasks.length,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: task.subtaskProgress,
                minHeight: 3,
                backgroundColor: subtle,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < task.subtasks.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        thickness: 0.75,
                        color: softLine,
                      ),
                    InkWell(
                      onTap: () => store.toggleSubtask(
                        task.id,
                        task.subtasks[i].id,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: task.subtasks[i].isDone
                                    ? theme.colorScheme.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: task.subtasks[i].isDone
                                      ? theme.colorScheme.primary
                                      : muted.withValues(alpha: 0.65),
                                  width: 1.4,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: task.subtasks[i].isDone
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 12,
                                      color: theme.colorScheme.onPrimary,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                task.subtasks[i].title(isBangla),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: task.subtasks[i].isDone
                                      ? muted
                                      : theme.colorScheme.onSurface,
                                  decoration: task.subtasks[i].isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    showTaskFormSheet(context, store, existing: task);
                  },
                  icon: const Icon(IconlyLight.edit, size: 18),
                  label: Text(tr.editAction),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleDelete(context, tr),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.cautionText,
                  ),
                  icon: const Icon(
                    IconlyLight.delete,
                    size: 18,
                    color: AppColors.cautionText,
                  ),
                  label: Text(tr.deleteAction),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                store.toggleTask(task.id);
                Navigator.of(context).pop();
              },
              child: Text(
                task.isCompleted ? tr.markUndoneAction : tr.markDoneAction,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDelete(BuildContext context, AppStrings tr) async {
    var proceed = true;
    if (store.confirmBeforeDelete) {
      proceed = await showMinimalConfirmDialog(
        context: context,
        title: tr.confirmDeleteTitle,
        body: tr.confirmDeleteBody,
        confirmLabel: tr.deleteAction,
        cancelLabel: tr.cancelAction,
      );
    }

    if (!proceed || !context.mounted) return;
    store.deleteTask(task.id);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr.snackTaskDeleted)),
    );
  }
}

Future<CustomCategory?> showAddCategorySheet(
  BuildContext context,
  TodoStore store,
) {
  return showMinimalBottomSheet<CustomCategory>(
    context: context,
    builder: (ctx) => _AddCategoryContent(store: store),
  );
}

class _AddCategoryContent extends StatefulWidget {
  final TodoStore store;

  const _AddCategoryContent({required this.store});

  @override
  State<_AddCategoryContent> createState() => _AddCategoryContentState();
}

class _AddCategoryContentState extends State<_AddCategoryContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _colorIndex = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final tr = widget.store.tr;
    final created = widget.store.addCustomCategory(
      name: _nameController.text.trim(),
      colorIndex: _colorIndex,
    );
    Navigator.of(context).pop(created);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr.snackCategoryAdded)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final tr = widget.store.tr;

    return Form(
      key: _formKey,
      child: MinimalBottomSheetShell(
        title: tr.newCategoryTitle,
        closeLabel: tr.cancelAction,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(hintText: tr.categoryNameHint),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return tr.categoryNameError;
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Text(
              tr.categoryColorLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < CustomCategory.paletteCount; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => setState(() => _colorIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 32,
                      height: 32,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _colorIndex == i
                              ? theme.colorScheme.primary
                              : Colors.transparent,
                          width: 1.8,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: CustomCategory.accentFor(i, isDark),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        footer: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _submit,
            child: Text(tr.createCategoryCta),
          ),
        ),
      ),
    );
  }
}

Future<void> showTaskFormSheet(
  BuildContext context,
  TodoStore store, {
  TodoItem? existing,
  TodoCategory? initialCategory,
  String? initialCustomCategoryId,
}) {
  return showMinimalBottomSheet<void>(
    context: context,
    builder: (ctx) => _TaskFormContent(
      store: store,
      existing: existing,
      initialCategory: initialCategory,
      initialCustomCategoryId: initialCustomCategoryId,
    ),
  );
}

class _TimeSlotOption {
  final int? hour;
  final int? minute;

  const _TimeSlotOption(this.hour, this.minute);
}

class _TaskFormContent extends StatefulWidget {
  final TodoStore store;
  final TodoItem? existing;
  final TodoCategory? initialCategory;
  final String? initialCustomCategoryId;

  const _TaskFormContent({
    required this.store,
    this.existing,
    this.initialCategory,
    this.initialCustomCategoryId,
  });

  @override
  State<_TaskFormContent> createState() => _TaskFormContentState();
}

class _TaskFormContentState extends State<_TaskFormContent> {
  static const List<_TimeSlotOption> _timeOptions = [
    _TimeSlotOption(null, null),
    _TimeSlotOption(9, 0),
    _TimeSlotOption(11, 30),
    _TimeSlotOption(15, 0),
    _TimeSlotOption(19, 0),
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late final TextEditingController _subtaskController;

  late TodoCategory _category;
  String? _customCategoryId;
  late TodoPriority _priority;
  late DateTime _dueDate;
  int? _dueHour;
  int? _dueMinute;
  late List<SubTask> _subtasks;
  bool _categoryManuallySelected = false;
  bool _wasAutoDetected = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final isBangla = widget.store.isBangla;

    _titleController = TextEditingController(
      text: existing?.title(isBangla) ?? '',
    );
    _notesController = TextEditingController(
      text: existing?.notes(isBangla) ?? '',
    );
    _subtaskController = TextEditingController();

    _category =
        existing?.category ?? widget.initialCategory ?? TodoCategory.work;
    _customCategoryId =
        existing?.customCategoryId ?? widget.initialCustomCategoryId;
    _categoryManuallySelected = existing != null ||
        widget.initialCategory != null ||
        widget.initialCustomCategoryId != null;
    _priority = existing?.priority ?? TodoPriority.medium;
    final now = DateTime.now();
    final initialDate = existing?.dueDate ?? now;
    _dueDate = DateTime(initialDate.year, initialDate.month, initialDate.day);
    _dueHour = existing?.dueHour;
    _dueMinute = existing?.dueMinute;
    _subtasks = existing != null ? List.of(existing.subtasks) : [];

    _titleController.addListener(_onComposerTextChanged);
    _notesController.addListener(_onComposerTextChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onComposerTextChanged);
    _notesController.removeListener(_onComposerTextChanged);
    _titleController.dispose();
    _notesController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _onComposerTextChanged() {
    if (_categoryManuallySelected) return;
    final detected = TodoCategoryX.detectFromText(
      '${_titleController.text} ${_notesController.text}',
    );
    if (detected != null && (detected != _category || !_wasAutoDetected)) {
      setState(() {
        _category = detected;
        _wasAutoDetected = true;
      });
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() {
        _dueDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _dueHour ?? 9,
        minute: _dueMinute ?? 0,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _dueHour = picked.hour;
        _dueMinute = picked.minute;
      });
    }
  }

  void _addSubtask() {
    final text = _subtaskController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subtasks.add(
        SubTask(
          id: 'sub_${DateTime.now().microsecondsSinceEpoch}_${_subtasks.length}',
          titleEn: text,
          titleBn: text,
        ),
      );
      _subtaskController.clear();
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    final notes = _notesController.text.trim();
    final dueWindow = TodoDueWindowX.fromDate(_dueDate);
    final tr = widget.store.tr;

    if (widget.existing == null) {
      widget.store.addTask(
        title: title,
        notes: notes,
        category: _category,
        customCategoryId: _customCategoryId,
        priority: _priority,
        dueWindow: dueWindow,
        dueDate: _dueDate,
        dueHour: _dueHour,
        dueMinute: _dueMinute,
        subtaskTitles: _subtasks.map((s) => s.titleEn).toList(),
      );
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr.snackTaskAdded)),
      );
    } else {
      widget.store.updateTask(
        widget.existing!.id,
        title: title,
        notes: notes,
        category: _category,
        customCategoryId: _customCategoryId,
        clearCustomCategory: _customCategoryId == null,
        priority: _priority,
        dueWindow: dueWindow,
        dueDate: _dueDate,
        dueHour: _dueHour,
        dueMinute: _dueMinute,
        clearTime: _dueHour == null,
        subtasks: _subtasks,
      );
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr.snackTaskUpdated)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final softLine = theme.colorScheme.outline.withValues(
      alpha: isDark ? 0.45 : 0.55,
    );
    final tr = widget.store.tr;
    final isBangla = widget.store.isBangla;
    final today = DateTime.now();
    final isCustomDate = !TodoDueWindow.values.any(
      (win) => _isSameDay(_dueDate, win.toDate(now: today)),
    );
    final isCustomTime = _dueHour != null &&
        !_timeOptions.any(
          (slot) => slot.hour == _dueHour && slot.minute == _dueMinute,
        );

    return Form(
      key: _formKey,
      child: MinimalBottomSheetShell(
        title: widget.existing == null ? tr.createTaskTitle : tr.editTaskTitle,
        closeLabel: tr.cancelAction,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                      // Unified Editorial Composer (Title + Optional Notes)
                      TextFormField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                        ),
                        decoration: InputDecoration(
                          hintText: tr.fieldTitleHint,
                          hintStyle: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: muted.withValues(alpha: 0.7),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return tr.titleValidationError;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _notesController,
                        minLines: 1,
                        maxLines: 3,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.85),
                        ),
                        decoration: InputDecoration(
                          hintText: tr.fieldNotesLabel,
                          hintStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: muted.withValues(alpha: 0.8),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                        ),
                      ),
                      Divider(height: 22, thickness: 0.75, color: softLine),

                      // Grouped Bento Metadata Card
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: softLine, width: 0.75),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Category Section (Auto-detect + Manual)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        IconlyLight.category,
                                        size: 15,
                                        color: muted,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        tr.fieldCategoryPickerLabel,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (_wasAutoDetected &&
                                          !_categoryManuallySelected)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: theme.colorScheme
                                                .surfaceContainerHighest,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            tr.autoDetectedBadge,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: muted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        for (var i = 0;
                                            i < TodoCategory.values.length;
                                            i++) ...[
                                          if (i > 0) const SizedBox(width: 8),
                                          MinimalPill(
                                            label: TodoCategory.values[i]
                                                .label(tr),
                                            colorDot: TodoCategory.values[i]
                                                .accentTint(isDark),
                                            active: _customCategoryId == null &&
                                                _category ==
                                                    TodoCategory.values[i],
                                            onTap: () => setState(() {
                                              _category =
                                                  TodoCategory.values[i];
                                              _customCategoryId = null;
                                              _categoryManuallySelected = true;
                                              _wasAutoDetected = false;
                                            }),
                                          ),
                                        ],
                                        for (final custom
                                            in widget.store.customCategories) ...[
                                          const SizedBox(width: 8),
                                          MinimalPill(
                                            label: custom.name,
                                            colorDot: custom.accentTint(isDark),
                                            active:
                                                _customCategoryId == custom.id,
                                            onTap: () => setState(() {
                                              _customCategoryId = custom.id;
                                              _categoryManuallySelected = true;
                                              _wasAutoDetected = false;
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
                                                await showAddCategorySheet(
                                              context,
                                              widget.store,
                                            );
                                            if (created != null && mounted) {
                                              setState(() {
                                                _customCategoryId = created.id;
                                                _categoryManuallySelected =
                                                    true;
                                                _wasAutoDetected = false;
                                              });
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(
                              height: 1,
                              indent: 14,
                              endIndent: 14,
                              thickness: 0.75,
                              color: softLine,
                            ),

                            // Priority Section
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        IconlyLight.star,
                                        size: 15,
                                        color: muted,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        tr.fieldPriorityLabel,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      for (var i = 0;
                                          i < TodoPriority.values.length;
                                          i++) ...[
                                        if (i > 0) const SizedBox(width: 8),
                                        Expanded(
                                          child: MinimalPill(
                                            label: TodoPriority.values[i]
                                                .label(tr),
                                            active: _priority ==
                                                TodoPriority.values[i],
                                            onTap: () => setState(
                                              () => _priority =
                                                  TodoPriority.values[i],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Divider(
                              height: 1,
                              indent: 14,
                              endIndent: 14,
                              thickness: 0.75,
                              color: softLine,
                            ),

                            // Schedule (Date) Section
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        IconlyLight.calendar,
                                        size: 15,
                                        color: muted,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        tr.fieldScheduleLabel,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      GestureDetector(
                                        onTap: _pickCustomDate,
                                        child: Text(
                                          tr.formatShortDate(_dueDate),
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        for (final win in TodoDueWindow.values) ...[
                                          MinimalPill(
                                            label: win.label(tr),
                                            active: _isSameDay(
                                              _dueDate,
                                              win.toDate(now: today),
                                            ),
                                            onTap: () {
                                              final d = win.toDate(now: today);
                                              setState(
                                                () => _dueDate = DateTime(
                                                  d.year,
                                                  d.month,
                                                  d.day,
                                                ),
                                              );
                                            },
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        MinimalPill(
                                          icon: IconlyLight.calendar,
                                          label: isCustomDate
                                              ? tr.formatShortDate(_dueDate)
                                              : tr.pickDateLabel,
                                          active: isCustomDate,
                                          onTap: _pickCustomDate,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(
                              height: 1,
                              indent: 14,
                              endIndent: 14,
                              thickness: 0.75,
                              color: softLine,
                            ),

                            // Time Slot Section
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        IconlyLight.time_circle,
                                        size: 15,
                                        color: muted,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        tr.fieldTimeLabel,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      GestureDetector(
                                        onTap: _pickCustomTime,
                                        child: Text(
                                          tr.formatTime(_dueHour, _dueMinute),
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        for (final slot in _timeOptions) ...[
                                          MinimalPill(
                                            label: tr.formatTime(
                                              slot.hour,
                                              slot.minute,
                                            ),
                                            active: _dueHour == slot.hour &&
                                                _dueMinute == slot.minute,
                                            onTap: () => setState(() {
                                              _dueHour = slot.hour;
                                              _dueMinute = slot.minute;
                                            }),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        MinimalPill(
                                          icon: IconlyLight.time_circle,
                                          label: isCustomTime
                                              ? tr.formatTime(
                                                  _dueHour,
                                                  _dueMinute,
                                                )
                                              : tr.pickTimeLabel,
                                          active: isCustomTime,
                                          onTap: _pickCustomTime,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Polished Bento Subtasks Card
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: softLine, width: 0.75),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                10,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    IconlyLight.tick_square,
                                    size: 15,
                                    color: muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    tr.fieldSubtasksLabel,
                                    style:
                                        theme.textTheme.labelMedium?.copyWith(
                                      color: muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (_subtasks.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme
                                            .colorScheme.surfaceContainerHighest,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        tr.digits(_subtasks.length),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Divider(height: 1, thickness: 0.75, color: softLine),
                            if (_subtasks.isNotEmpty)
                              for (var i = 0; i < _subtasks.length; i++) ...[
                                if (i > 0)
                                  Divider(
                                    height: 1,
                                    indent: 14,
                                    endIndent: 14,
                                    thickness: 0.75,
                                    color: softLine,
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 20,
                                        height: 20,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: theme.colorScheme.outline,
                                            width: 1.4,
                                          ),
                                        ),
                                        child: Text(
                                          tr.digits(i + 1),
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: muted,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _subtasks[i].title(isBangla),
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => setState(
                                          () => _subtasks.removeAt(i),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: Icon(
                                            IconlyLight.close_square,
                                            size: 18,
                                            color: muted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            Container(
                              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.45),
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(15),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _subtaskController,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _addSubtask(),
                                      style: theme.textTheme.bodyMedium,
                                      decoration: InputDecoration(
                                        hintText: tr.addSubtaskHint,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        filled: false,
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Semantics(
                                    button: true,
                                    label: tr.addSubtaskButton,
                                    child: Material(
                                      color: theme.colorScheme.primary,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        onTap: _addSubtask,
                                        customBorder: const CircleBorder(),
                                        child: SizedBox(
                                          width: 32,
                                          height: 32,
                                          child: Icon(
                                            IconlyLight.plus,
                                            size: 18,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
        footer: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _submit,
            child: Text(
              widget.existing == null ? tr.saveTaskCta : tr.updateTaskCta,
            ),
          ),
        ),
      ),
    );
  }
}
