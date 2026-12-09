import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/companion_models.dart';
import '../models/editorial_character.dart';
import '../models/todo_models.dart';

enum TodayFilter {
  all,
  pending,
  completed,
  priority,
}

enum PlannerSubView {
  timer,
  journey,
  farm,
  schedule,
  upcoming,
  archive,
}

class TodoStore extends ChangeNotifier {
  static const _kTasksKey = 'monotask_tasks_v1';
  static const _kNotificationsKey = 'monotask_notifications_v1';
  static const _kIsDarkKey = 'monotask_is_dark';
  static const _kIsBanglaKey = 'monotask_is_bangla';
  static const _kShowCompletedKey = 'monotask_show_completed';
  static const _kRemindersKey = 'monotask_reminders';
  static const _kConfirmDeleteKey = 'monotask_confirm_delete';
  static const _kFocusSessionsKey = 'monotask_focus_sessions';
  static const _kTodayCompanionKey = 'monotask_today_companion';
  static const _kFocusCompanionKey = 'monotask_focus_companion';
  static const _kTodayCharacterKey = 'monotask_today_editorial_character';
  static const _kFocusCharacterKey = 'monotask_focus_editorial_character';
  static const _kAutoTodayCharacterKey = 'monotask_auto_today_character';
  static const _kDailyReflectionsKey = 'monotask_daily_reflections_v1';
  static const _kDailyFocusSessionsKey = 'monotask_daily_focus_sessions_v1';
  static const _kFarmResidentsKey = 'monotask_farm_residents_v1';
  static const _kDailyFarmDateKey = 'monotask_daily_farm_date';
  static const _kFarmEggsKey = 'monotask_farm_eggs';
  static const String _kCustomCategoriesKey =
      'minimal_todo_custom_categories_v1';

  final SharedPreferences? _prefs;

  bool _isDark;
  bool _isBangla;
  bool _showCompletedInToday;
  bool _remindersEnabled;
  bool _confirmBeforeDelete;

  List<TodoItem> _tasks;
  List<AppNotification> _notifications;
  List<FarmResident> _farmResidents = [];
  List<CustomCategory> _customCategories = [];

  CompanionKind _selectedTodayCompanion = CompanionKind.chick;
  CompanionKind _selectedFocusCompanion = CompanionKind.dog;
  EditorialCharacter _selectedTodayCharacter = EditorialCharacter.reader;
  EditorialCharacter _selectedFocusCharacter = EditorialCharacter.focus;
  bool _autoTodayCharacter = true;
  Map<String, String> _dailyReflections = {};
  Map<String, int> _dailyFocusSessions = {};
  String? _lastDailyFarmDate;
  int _farmEggsCollected = 0;

  Timer? _focusTimer;
  int _selectedTabIndex = 0;
  PlannerSubView _plannerSubView = PlannerSubView.timer;
  int _focusDurationMinutes = 25;
  int _focusRemainingSeconds = 25 * 60;
  bool _focusIsRunning = false;
  int _focusCompletedSessions = 0;
  String? _focusedTaskId;

  TodoStore._(
    this._tasks,
    this._notifications,
    this._prefs,
    this._isDark,
    this._isBangla,
    this._showCompletedInToday,
    this._remindersEnabled,
    this._confirmBeforeDelete,
  );

  factory TodoStore.inMemory({
    bool isDark = false,
    bool isBangla = false,
    List<TodoItem>? initialTasks,
    List<AppNotification>? initialNotifications,
    List<FarmResident>? initialFarmResidents,
  }) {
    final now = DateTime.now();
    final store = TodoStore._(
      List.of(initialTasks ?? const []),
      List.of(initialNotifications ?? const []),
      null,
      isDark,
      isBangla,
      true,
      true,
      true,
    );
    store._farmResidents = List.of(initialFarmResidents ?? const []);
    store.syncDailyEggs(now: now, notify: false);
    return store;
  }

  static Future<TodoStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    final isDark = prefs.getBool(_kIsDarkKey) ?? false;
    final isBangla = prefs.getBool(_kIsBanglaKey) ?? false;
    final showCompleted = prefs.getBool(_kShowCompletedKey) ?? true;
    final reminders = prefs.getBool(_kRemindersKey) ?? true;
    final confirmDelete = prefs.getBool(_kConfirmDeleteKey) ?? true;

    List<TodoItem> tasks = [];
    final rawTasks = prefs.getString(_kTasksKey);
    if (rawTasks != null) {
      try {
        final decoded = jsonDecode(rawTasks) as List<dynamic>;
        tasks = decoded
            .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        tasks = [];
      }
    }

    List<AppNotification> notifications = [];
    final rawNotifs = prefs.getString(_kNotificationsKey);
    if (rawNotifs != null) {
      try {
        final decoded = jsonDecode(rawNotifs) as List<dynamic>;
        notifications = decoded
            .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        notifications = [];
      }
    }

    List<FarmResident> residents = [];
    final rawFarm = prefs.getString(_kFarmResidentsKey);
    if (rawFarm != null) {
      try {
        final decoded = jsonDecode(rawFarm) as List<dynamic>;
        residents = decoded
            .map((e) => FarmResident.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        residents = [];
      }
    }

    final todayKindName = prefs.getString(_kTodayCompanionKey);
    final focusKindName = prefs.getString(_kFocusCompanionKey);

    List<CustomCategory> customCategories = [];
    final rawCustomCats = prefs.getString(_kCustomCategoriesKey);
    if (rawCustomCats != null) {
      try {
        final decoded = jsonDecode(rawCustomCats) as List<dynamic>;
        customCategories = decoded
            .map((e) => CustomCategory.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        customCategories = [];
      }
    }

    final store = TodoStore._(
      tasks,
      notifications,
      prefs,
      isDark,
      isBangla,
      showCompleted,
      reminders,
      confirmDelete,
    );
    store._focusCompletedSessions = prefs.getInt(_kFocusSessionsKey) ?? 0;
    store._farmResidents = residents;
    store._customCategories = customCategories;
    store._lastDailyFarmDate = prefs.getString(_kDailyFarmDateKey);
    store._farmEggsCollected = prefs.getInt(_kFarmEggsKey) ?? 0;
    if (todayKindName != null) {
      store._selectedTodayCompanion = CompanionKind.values.firstWhere(
        (e) => e.name == todayKindName,
        orElse: () => CompanionKind.chick,
      );
    }
    if (focusKindName != null) {
      store._selectedFocusCompanion = CompanionKind.values.firstWhere(
        (e) => e.name == focusKindName,
        orElse: () => CompanionKind.dog,
      );
    }
    final todayCharName = prefs.getString(_kTodayCharacterKey);
    if (todayCharName != null) {
      store._selectedTodayCharacter = EditorialCharacter.values.firstWhere(
        (e) => e.name == todayCharName,
        orElse: () => EditorialCharacter.reader,
      );
    }
    final focusCharName = prefs.getString(_kFocusCharacterKey);
    if (focusCharName != null) {
      store._selectedFocusCharacter = EditorialCharacter.values.firstWhere(
        (e) => e.name == focusCharName,
        orElse: () => EditorialCharacter.focus,
      );
    }
    store._autoTodayCharacter =
        prefs.getBool(_kAutoTodayCharacterKey) ?? true;
    final reflRaw = prefs.getString(_kDailyReflectionsKey);
    if (reflRaw != null && reflRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(reflRaw) as Map<String, dynamic>;
        store._dailyReflections = decoded.map(
          (k, v) => MapEntry(k, v.toString()),
        );
      } catch (_) {}
    }
    final focusDailyRaw = prefs.getString(_kDailyFocusSessionsKey);
    if (focusDailyRaw != null && focusDailyRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(focusDailyRaw) as Map<String, dynamic>;
        store._dailyFocusSessions = decoded.map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        );
      } catch (_) {}
    }
    store.syncDailyEggs(now: now, notify: false);
    return store;
  }

  bool get isDark => _isDark;
  bool get isBangla => _isBangla;
  bool get showCompletedInToday => _showCompletedInToday;
  bool get remindersEnabled => _remindersEnabled;
  bool get confirmBeforeDelete => _confirmBeforeDelete;

  AppStrings get tr => AppStrings(_isBangla);

  List<TodoItem> get tasks => List.unmodifiable(_tasks);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<CustomCategory> get customCategories =>
      List.unmodifiable(_customCategories);

  CustomCategory? customCategoryById(String? id) {
    if (id == null) return null;
    for (final c in _customCategories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String categoryLabelFor(TodoItem task) {
    return customCategoryById(task.customCategoryId)?.name ??
        task.category.label(tr);
  }

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  List<TodoItem> todayTasks({TodayFilter filter = TodayFilter.all}) {
    final now = DateTime.now();
    final todayList = _tasks.where((t) => t.isDueToday(now: now)).where((t) {
      if (!_showCompletedInToday &&
          filter == TodayFilter.all &&
          t.isCompleted) {
        return false;
      }
      switch (filter) {
        case TodayFilter.all:
          return true;
        case TodayFilter.pending:
          return !t.isCompleted;
        case TodayFilter.completed:
          return t.isCompleted;
        case TodayFilter.priority:
          return t.priority == TodoPriority.high || t.isStarred;
      }
    }).toList();

    todayList.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      if (a.priority != b.priority) {
        return b.priority.index.compareTo(a.priority.index);
      }
      final aMins = (a.dueHour ?? 23) * 60 + (a.dueMinute ?? 59);
      final bMins = (b.dueHour ?? 23) * 60 + (b.dueMinute ?? 59);
      return aMins.compareTo(bMins);
    });
    return todayList;
  }

  int get todayTotalCount =>
      _tasks.where((t) => t.isDueToday(now: DateTime.now())).length;

  int get todayCompletedCount => _tasks
      .where((t) => t.isDueToday(now: DateTime.now()) && t.isCompleted)
      .length;

  int get todayRemainingCount => todayTotalCount - todayCompletedCount;

  int get totalPendingCount => _tasks.where((t) => !t.isCompleted).length;

  int get completedTotalCount => _tasks.where((t) => t.isCompleted).length;

  double get todayCompletionRate {
    if (todayTotalCount == 0) return 0.0;
    return todayCompletedCount / todayTotalCount;
  }

  List<TodoItem> tasksForCategory(TodoCategory category) {
    return _tasks
        .where((t) => t.customCategoryId == null && t.category == category)
        .toList();
  }

  List<TodoItem> tasksForCustomCategory(String customCategoryId) {
    return _tasks.where((t) => t.customCategoryId == customCategoryId).toList();
  }

  CustomCategory addCustomCategory({
    required String name,
    required int colorIndex,
  }) {
    final trimmed = name.trim();
    final created = CustomCategory(
      id: 'cat_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      colorIndex: colorIndex,
    );
    _customCategories = [..._customCategories, created];
    _persistCustomCategories();
    notifyListeners();
    return created;
  }

  void deleteCustomCategory(String id) {
    _customCategories = _customCategories.where((c) => c.id != id).toList();
    _tasks = _tasks
        .map(
          (t) => t.customCategoryId == id
              ? t.copyWith(clearCustomCategory: true)
              : t,
        )
        .toList();
    _persistCustomCategories();
    _persistTasks();
    notifyListeners();
  }

  void setDark(bool value) {
    if (_isDark == value) return;
    _isDark = value;
    _prefs?.setBool(_kIsDarkKey, value);
    notifyListeners();
  }

  void setBangla(bool value) {
    if (_isBangla == value) return;
    _isBangla = value;
    _prefs?.setBool(_kIsBanglaKey, value);
    notifyListeners();
  }

  void setShowCompletedInToday(bool value) {
    _showCompletedInToday = value;
    _prefs?.setBool(_kShowCompletedKey, value);
    notifyListeners();
  }

  void setRemindersEnabled(bool value) {
    _remindersEnabled = value;
    _prefs?.setBool(_kRemindersKey, value);
    notifyListeners();
  }

  void setConfirmBeforeDelete(bool value) {
    _confirmBeforeDelete = value;
    _prefs?.setBool(_kConfirmDeleteKey, value);
    notifyListeners();
  }

  void addTask({
    required String title,
    String notes = '',
    required TodoCategory category,
    String? customCategoryId,
    required TodoPriority priority,
    required TodoDueWindow dueWindow,
    DateTime? dueDate,
    int? dueHour,
    int? dueMinute,
    bool isStarred = false,
    List<String> subtaskTitles = const [],
  }) {
    final now = DateTime.now();
    final id = 'task_${now.microsecondsSinceEpoch}';
    final subtasks = [
      for (var i = 0; i < subtaskTitles.length; i++)
        SubTask(
          id: '${id}_sub_$i',
          titleEn: subtaskTitles[i],
          titleBn: subtaskTitles[i],
        ),
    ];

    final item = TodoItem(
      id: id,
      titleEn: title,
      titleBn: title,
      notesEn: notes,
      notesBn: notes,
      category: category,
      customCategoryId: customCategoryId,
      priority: priority,
      dueDate: dueDate ?? dueWindow.toDate(now: now),
      dueHour: dueHour,
      dueMinute: dueMinute,
      isStarred: isStarred,
      subtasks: subtasks,
      createdAt: now,
    );

    _tasks = [item, ..._tasks];
    _persistTasks();
    notifyListeners();
  }

  void updateTask(
    String id, {
    required String title,
    String notes = '',
    required TodoCategory category,
    String? customCategoryId,
    bool clearCustomCategory = false,
    required TodoPriority priority,
    required TodoDueWindow dueWindow,
    DateTime? dueDate,
    int? dueHour,
    int? dueMinute,
    bool clearTime = false,
    bool? isStarred,
    List<SubTask>? subtasks,
  }) {
    final now = DateTime.now();
    _tasks = _tasks.map((t) {
      if (t.id != id) return t;
      return t.copyWith(
        titleEn: title,
        titleBn: title,
        notesEn: notes,
        notesBn: notes,
        category: category,
        customCategoryId: customCategoryId,
        clearCustomCategory: clearCustomCategory,
        priority: priority,
        dueDate: dueDate ?? dueWindow.toDate(now: now),
        dueHour: dueHour,
        dueMinute: dueMinute,
        clearTime: clearTime,
        isStarred: isStarred ?? t.isStarred,
        subtasks: subtasks ?? t.subtasks,
      );
    }).toList();
    _persistTasks();
    notifyListeners();
  }

  void toggleTask(String id) {
    final now = DateTime.now();
    TodoItem? completedItem;
    _tasks = _tasks.map((t) {
      if (t.id != id) return t;
      final nextDone = !t.isCompleted;
      final updated = t.copyWith(
        isCompleted: nextDone,
        completedAt: nextDone ? now : null,
        clearCompletedAt: !nextDone,
      );
      if (nextDone) completedItem = updated;
      return updated;
    }).toList();

    if (completedItem != null && _remindersEnabled) {
      final item = completedItem!;
      _notifications = [
        AppNotification(
          id: 'notif_${now.microsecondsSinceEpoch}',
          titleEn: 'Task completed',
          titleBn: 'কাজ সম্পন্ন হয়েছে',
          bodyEn: 'Finished "${item.titleEn}".',
          bodyBn: '“${item.titleBn}” সম্পন্ন হিসেবে চিহ্নিত হয়েছে।',
          createdAt: now,
        ),
        ..._notifications,
      ];
      _persistNotifications();
    }

    _persistTasks();

    // Graduate Today companion into the Farm when daily tasks hit 100%
    if (todayTotalCount > 0 && todayCompletedCount == todayTotalCount) {
      final todayKey = '${now.year}-${now.month}-${now.day}';
      if (_lastDailyFarmDate != todayKey) {
        _lastDailyFarmDate = todayKey;
        _prefs?.setString(_kDailyFarmDateKey, todayKey);
        _addResidentToFarmInternal(
          _selectedTodayCompanion,
          FarmSource.dailyTasks,
          now,
        );
      }
    }

    notifyListeners();
  }

  void toggleSubtask(String taskId, String subtaskId) {
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      final updatedSubs = t.subtasks
          .map((s) => s.id == subtaskId ? s.copyWith(isDone: !s.isDone) : s)
          .toList();
      return t.copyWith(subtasks: updatedSubs);
    }).toList();
    _persistTasks();
    notifyListeners();
  }

  void toggleStar(String id) {
    _tasks = _tasks
        .map((t) => t.id == id ? t.copyWith(isStarred: !t.isStarred) : t)
        .toList();
    _persistTasks();
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks = _tasks.where((t) => t.id != id).toList();
    _persistTasks();
    notifyListeners();
  }

  int clearCompleted() {
    final removed = _tasks.where((t) => t.isCompleted).length;
    if (removed == 0) return 0;
    _tasks = _tasks.where((t) => !t.isCompleted).toList();
    _persistTasks();
    notifyListeners();
    return removed;
  }

  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    _persistNotifications();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    _persistNotifications();
    notifyListeners();
  }

  void clearNotifications() {
    _notifications = [];
    _persistNotifications();
    notifyListeners();
  }

  // --- Navigation & Focus Timer ---
  int get selectedTabIndex => _selectedTabIndex;
  PlannerSubView get plannerSubView => _plannerSubView;

  void setSelectedTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    if (index == 2 && _plannerSubView == PlannerSubView.farm) {
      syncDailyEggs(notify: false);
    }
    notifyListeners();
  }

  void setPlannerSubView(PlannerSubView view) {
    if (_plannerSubView == view) return;
    _plannerSubView = view;
    if (view == PlannerSubView.farm) {
      syncDailyEggs(notify: false);
    }
    notifyListeners();
  }

  void openFocusForTask(String taskId) {
    _focusedTaskId = taskId;
    _plannerSubView = PlannerSubView.timer;
    _selectedTabIndex = 2;
    notifyListeners();
  }

  void openFarm() {
    syncDailyEggs(notify: false);
    _plannerSubView = PlannerSubView.farm;
    _selectedTabIndex = 2;
    notifyListeners();
  }

  // --- Companion Selection & Farm System ---
  CompanionKind get selectedTodayCompanion => _selectedTodayCompanion;
  CompanionKind get selectedFocusCompanion => _selectedFocusCompanion;
  EditorialCharacter get selectedTodayCharacter => _selectedTodayCharacter;
  EditorialCharacter get selectedFocusCharacter => _selectedFocusCharacter;
  bool get autoTodayCharacter => _autoTodayCharacter;

  EditorialCharacter get activeTodayCharacter {
    if (!_autoTodayCharacter) return _selectedTodayCharacter;
    if (todayTotalCount > 0 && todayCompletedCount == todayTotalCount) {
      return EditorialCharacter.celebration;
    }
    if (todayCompletedCount > 0) return EditorialCharacter.focus;
    if (todayTotalCount > 0) return EditorialCharacter.journaling;
    return EditorialCharacter.reader;
  }
  List<FarmResident> get farmResidents => List.unmodifiable(_farmResidents);
  int get farmTotalMeals =>
      _farmResidents.fold<int>(0, (sum, r) => sum + r.mealsEaten);
  int get farmEggsCollected => _farmEggsCollected;
  int get farmReadyEggsCount => _farmResidents
      .where((r) => r.kind == CompanionKind.chick && r.hasUncollectedEgg)
      .length;

  /// Evaluates 24-hour egg-laying cadence for every chicken in the Farm.
  bool syncDailyEggs({DateTime? now, bool notify = true}) {
    final ref = now ?? DateTime.now();
    var changed = false;
    _farmResidents = _farmResidents.map((r) {
      if (r.kind != CompanionKind.chick || r.hasUncollectedEgg) {
        return r;
      }
      final anchor = r.lastEggLaidAt ?? r.joinedAt;
      if (ref.difference(anchor) >= const Duration(hours: 24)) {
        changed = true;
        return r.copyWith(
          hasUncollectedEgg: true,
          lastEggLaidAt: ref,
        );
      }
      return r;
    }).toList();

    if (changed) {
      _persistFarm();
      if (notify) notifyListeners();
    }
    return changed;
  }

  void collectFarmEgg(String residentId) {
    final now = DateTime.now();
    var collected = false;
    _farmResidents = _farmResidents.map((r) {
      if (r.id == residentId && r.hasUncollectedEgg) {
        collected = true;
        return r.copyWith(
          hasUncollectedEgg: false,
          lastEggLaidAt: now,
        );
      }
      return r;
    }).toList();
    if (!collected) return;

    _farmEggsCollected += 1;
    _prefs?.setInt(_kFarmEggsKey, _farmEggsCollected);
    _persistFarm();
    notifyListeners();
  }

  void selectTodayCompanion(CompanionKind kind) {
    if (_selectedTodayCompanion == kind) return;
    _selectedTodayCompanion = kind;
    _prefs?.setString(_kTodayCompanionKey, kind.name);
    notifyListeners();
  }

  void selectFocusCompanion(CompanionKind kind) {
    if (_selectedFocusCompanion == kind) return;
    _selectedFocusCompanion = kind;
    _prefs?.setString(_kFocusCompanionKey, kind.name);
    notifyListeners();
  }

  void selectTodayCharacter(EditorialCharacter character) {
    final changed =
        _selectedTodayCharacter != character || _autoTodayCharacter;
    if (!changed) return;
    _selectedTodayCharacter = character;
    _autoTodayCharacter = false;
    _prefs?.setString(_kTodayCharacterKey, character.name);
    _prefs?.setBool(_kAutoTodayCharacterKey, false);
    notifyListeners();
  }

  void setAutoTodayCharacter(bool value) {
    if (_autoTodayCharacter == value) return;
    _autoTodayCharacter = value;
    _prefs?.setBool(_kAutoTodayCharacterKey, value);
    notifyListeners();
  }

  static String dateKeyOf(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static DateTime _dateFromKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  String? reflectionForDate(DateTime date) =>
      _dailyReflections[dateKeyOf(date)];

  String? get todayReflection => reflectionForDate(DateTime.now());

  void saveDailyReflection(String text, {DateTime? date}) {
    final key = dateKeyOf(date ?? DateTime.now());
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _dailyReflections.remove(key);
    } else {
      _dailyReflections[key] = trimmed;
    }
    _prefs?.setString(_kDailyReflectionsKey, jsonEncode(_dailyReflections));
    notifyListeners();
  }

  int get currentStreakDays {
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);

    bool hasActivity(DateTime d) {
      final key = dateKeyOf(d);
      final doneTasks = _tasks.any(
        (t) => t.isCompleted && dateKeyOf(t.dueDate) == key,
      );
      final focus = (_dailyFocusSessions[key] ?? 0) > 0;
      final refl = (_dailyReflections[key] ?? '').trim().isNotEmpty;
      return doneTasks || focus || refl;
    }

    if (!hasActivity(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (hasActivity(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DailyStoryChapter> get storyChapters {
    final todayKey = dateKeyOf(DateTime.now());
    final allKeys = <String>{
      todayKey,
      ..._dailyReflections.keys,
      ..._dailyFocusSessions.keys,
      for (final t in _tasks) dateKeyOf(t.dueDate),
    };

    final activeKeys = <String>[];
    for (final key in allKeys) {
      final dayTasks = _tasks.where((t) => dateKeyOf(t.dueDate) == key).toList();
      final done = dayTasks.where((t) => t.isCompleted).length;
      final focus = _dailyFocusSessions[key] ?? 0;
      final refl = (_dailyReflections[key] ?? '').trim();
      if (key == todayKey || done > 0 || focus > 0 || refl.isNotEmpty) {
        activeKeys.add(key);
      }
    }

    activeKeys.sort();
    final chapters = <DailyStoryChapter>[];
    for (var i = 0; i < activeKeys.length; i++) {
      final key = activeKeys[i];
      final dayTasks = _tasks.where((t) => dateKeyOf(t.dueDate) == key).toList();
      final total = dayTasks.length;
      final done = dayTasks.where((t) => t.isCompleted).length;
      final focus = _dailyFocusSessions[key] ?? 0;
      final refl = _dailyReflections[key];

      final EditorialCharacter character;
      if (total > 0 && done == total) {
        character = EditorialCharacter.celebration;
      } else if (refl != null && refl.trim().isNotEmpty) {
        character = EditorialCharacter.journaling;
      } else if (focus > 0) {
        character = EditorialCharacter.focus;
      } else if (done >= 2) {
        character = EditorialCharacter.plantCare;
      } else {
        character = EditorialCharacter.reader;
      }

      chapters.add(
        DailyStoryChapter(
          dateKey: key,
          date: _dateFromKey(key),
          chapterNumber: i + 1,
          completedTasks: done,
          totalTasks: total,
          focusSessions: focus,
          reflection: refl,
          character: character,
        ),
      );
    }

    return chapters.reversed.toList();
  }

  void selectFocusCharacter(EditorialCharacter character) {
    if (_selectedFocusCharacter == character) return;
    _selectedFocusCharacter = character;
    _prefs?.setString(_kFocusCharacterKey, character.name);
    notifyListeners();
  }

  void recordResidentFed(String residentId) {
    _farmResidents = _farmResidents
        .map(
          (r) => r.id == residentId ? r.copyWith(mealsEaten: r.mealsEaten + 1) : r,
        )
        .toList();
    _persistFarm();
    notifyListeners();
  }

  void _addResidentToFarmInternal(
    CompanionKind kind,
    FarmSource source,
    DateTime now,
  ) {
    final resident = FarmResident(
      id: 'farm_${now.microsecondsSinceEpoch}_${_farmResidents.length}',
      kind: kind,
      source: source,
      joinedAt: now,
      lastEggLaidAt: kind == CompanionKind.chick ? now : null,
      hasUncollectedEgg: false,
    );
    _farmResidents = [resident, ..._farmResidents];
    _persistFarm();

    if (_remindersEnabled) {
      final enName = const AppStrings(false).companionKindName(kind);
      final bnName = const AppStrings(true).companionKindName(kind);
      _notifications = [
        AppNotification(
          id: 'notif_farm_${now.microsecondsSinceEpoch}',
          titleEn: 'New companion in Farm',
          titleBn: 'খামারে নতুন সঙ্গী যোগ হয়েছে',
          bodyEn: '$enName graduated and joined your Farm!',
          bodyBn: '$bnName বড় হয়ে আপনার খামারে যোগ দিয়েছে!',
          createdAt: now,
        ),
        ..._notifications,
      ];
      _persistNotifications();
    }
  }

  void _persistFarm() {
    if (_prefs == null) return;
    _prefs.setString(
      _kFarmResidentsKey,
      jsonEncode(_farmResidents.map((e) => e.toJson()).toList()),
    );
  }

  int get focusDurationMinutes => _focusDurationMinutes;
  int get focusTotalSeconds => _focusDurationMinutes * 60;
  int get focusRemainingSeconds => _focusRemainingSeconds;
  int get focusElapsedSeconds =>
      (focusTotalSeconds - _focusRemainingSeconds).clamp(0, focusTotalSeconds);
  double get focusProgress {
    if (focusTotalSeconds == 0) return 0.0;
    return (focusElapsedSeconds / focusTotalSeconds).clamp(0.0, 1.0);
  }

  bool get focusIsRunning => _focusIsRunning;
  bool get focusIsComplete => _focusRemainingSeconds == 0;
  int get focusCompletedSessions => _focusCompletedSessions;
  String? get focusedTaskId => _focusedTaskId;

  TodoItem? get focusedTask {
    if (_focusedTaskId == null) return null;
    for (final t in _tasks) {
      if (t.id == _focusedTaskId) return t;
    }
    return null;
  }

  void selectFocusMinutes(int minutes) {
    _focusTimer?.cancel();
    _focusIsRunning = false;
    _focusDurationMinutes = minutes;
    _focusRemainingSeconds = minutes * 60;
    notifyListeners();
  }

  void selectFocusTask(String? taskId) {
    _focusedTaskId = taskId;
    notifyListeners();
  }

  void startFocusTimer() {
    if (_focusIsRunning) return;
    if (_focusRemainingSeconds <= 0) {
      _focusRemainingSeconds = focusTotalSeconds;
    }
    _focusIsRunning = true;
    _focusTimer?.cancel();
    _focusTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => advanceFocusTick(),
    );
    notifyListeners();
  }

  void pauseFocusTimer() {
    if (!_focusIsRunning) return;
    _focusTimer?.cancel();
    _focusIsRunning = false;
    notifyListeners();
  }

  void resetFocusTimer() {
    _focusTimer?.cancel();
    _focusIsRunning = false;
    _focusRemainingSeconds = focusTotalSeconds;
    notifyListeners();
  }

  void advanceFocusTick([int seconds = 1]) {
    if (_focusRemainingSeconds <= 0) return;
    _focusRemainingSeconds =
        (_focusRemainingSeconds - seconds).clamp(0, focusTotalSeconds);
    if (_focusRemainingSeconds == 0) {
      final now = DateTime.now();
      _focusTimer?.cancel();
      _focusIsRunning = false;
      _focusCompletedSessions += 1;
      _prefs?.setInt(_kFocusSessionsKey, _focusCompletedSessions);
      final todayKey = dateKeyOf(now);
      _dailyFocusSessions[todayKey] = (_dailyFocusSessions[todayKey] ?? 0) + 1;
      _prefs?.setString(
        _kDailyFocusSessionsKey,
        jsonEncode(_dailyFocusSessions),
      );

      _addResidentToFarmInternal(
        _selectedFocusCompanion,
        FarmSource.focus,
        now,
      );

      if (_remindersEnabled) {
        final task = focusedTask;
        final bodyEn = task != null
            ? 'Completed ${_focusDurationMinutes}m focus on "${task.titleEn}".'
            : 'Completed a ${_focusDurationMinutes}m focus session.';
        final bodyBn = task != null
            ? '“${task.titleBn}” কাজে ${AppStrings(true).digits(_focusDurationMinutes)} মিনিটের ফোকাস সেশন সম্পন্ন হয়েছে।'
            : '${AppStrings(true).digits(_focusDurationMinutes)} মিনিটের ফোকাস সেশন সম্পন্ন হয়েছে।';
        _notifications = [
          AppNotification(
            id: 'notif_focus_${now.microsecondsSinceEpoch}',
            titleEn: 'Focus session complete',
            titleBn: 'ফোকাস সেশন সম্পন্ন হয়েছে',
            bodyEn: bodyEn,
            bodyBn: bodyBn,
            createdAt: now,
          ),
          ..._notifications,
        ];
        _persistNotifications();
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    super.dispose();
  }

  void _persistTasks() {
    if (_prefs == null) return;
    _prefs.setString(
      _kTasksKey,
      jsonEncode(_tasks.map((e) => e.toJson()).toList()),
    );
  }

  void _persistNotifications() {
    if (_prefs == null) return;
    _prefs.setString(
      _kNotificationsKey,
      jsonEncode(_notifications.map((e) => e.toJson()).toList()),
    );
  }

  void _persistCustomCategories() {
    if (_prefs == null) return;
    _prefs.setString(
      _kCustomCategoriesKey,
      jsonEncode(_customCategories.map((e) => e.toJson()).toList()),
    );
  }
}
