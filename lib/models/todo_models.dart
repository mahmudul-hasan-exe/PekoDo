import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';

enum TodoCategory {
  work,
  personal,
  study,
  errands,
}

extension TodoCategoryX on TodoCategory {
  String label(AppStrings tr) {
    switch (this) {
      case TodoCategory.work:
        return tr.catWork;
      case TodoCategory.personal:
        return tr.catPersonal;
      case TodoCategory.study:
        return tr.catStudy;
      case TodoCategory.errands:
        return tr.catErrands;
    }
  }

  /// Subtle editorial accent tint used exclusively inside uniform emblems
  /// and optional category pill dots.
  Color accentTint(bool isDark) {
    switch (this) {
      case TodoCategory.work:
        return isDark ? const Color(0xFF93C5FD) : const Color(0xFF2563EB);
      case TodoCategory.personal:
        return isDark ? const Color(0xFF86EFAC) : const Color(0xFF059669);
      case TodoCategory.study:
        return isDark ? const Color(0xFFC4B5FD) : const Color(0xFF7C3AED);
      case TodoCategory.errands:
        return isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706);
    }
  }

  /// Detects a matching [TodoCategory] from English or Bangla task text.
  static TodoCategory? detectFromText(String text) {
    final normalized = text.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    const studyKeywords = [
      'study',
      'exam',
      'homework',
      'assignment',
      'lecture',
      'class',
      'read',
      'book',
      'course',
      'chapter',
      'quiz',
      'thesis',
      'research',
      'learn',
      'math',
      'পড়া',
      'পড়াশোনা',
      'পরীক্ষা',
      'বই',
      'ক্লাস',
      'অ্যাসাইনমেন্ট',
      'হোমওয়ার্ক',
      'অধ্যায়',
      'কোর্স',
      'শেখা',
    ];
    for (final kw in studyKeywords) {
      if (normalized.contains(kw)) return TodoCategory.study;
    }

    const personalKeywords = [
      'gym',
      'workout',
      'walk',
      'run',
      'doctor',
      'family',
      'mom',
      'dad',
      'friend',
      'birthday',
      'dinner',
      'sleep',
      'meditate',
      'health',
      'home',
      'জিম',
      'ব্যায়াম',
      'হাঁটা',
      'ডাক্তার',
      'পরিবার',
      'মা',
      'বাবা',
      'বন্ধু',
      'জন্মদিন',
      'স্বাস্থ্য',
      'বাসা',
      'ঘুম',
      'ব্যক্তিগত',
    ];
    for (final kw in personalKeywords) {
      if (normalized.contains(kw)) return TodoCategory.personal;
    }

    const workKeywords = [
      'office',
      'work',
      'meeting',
      'client',
      'report',
      'project',
      'deploy',
      'email',
      'mail',
      'presentation',
      'deadline',
      'sprint',
      'code',
      'review',
      'design',
      'invoice',
      'team',
      'অফিস',
      'কাজ',
      'মিটিং',
      'রিপোর্ট',
      'প্রজেক্ট',
      'ক্লায়েন্ট',
      'ইমেইল',
      'মেইল',
      'প্রেজেন্টেশন',
      'ডেডলাইন',
      'টিম',
    ];
    for (final kw in workKeywords) {
      if (normalized.contains(kw)) return TodoCategory.work;
    }

    const errandsKeywords = [
      'buy',
      'shop',
      'grocery',
      'market',
      'bill',
      'pay',
      'bank',
      'pharmacy',
      'medicine',
      'laundry',
      'clean',
      'repair',
      'pickup',
      'deliver',
      'order',
      'বাজার',
      'কেনা',
      'কেনাকাটা',
      'বিল',
      'ব্যাংক',
      'ওষুধ',
      'লন্ড্রি',
      'পরিষ্কার',
      'মেরামত',
      'অর্ডার',
      'ডেলিভারি',
    ];
    for (final kw in errandsKeywords) {
      if (normalized.contains(kw)) return TodoCategory.errands;
    }

    return null;
  }
  static const _paletteLight = [
    Color(0xFF2563EB),
    Color(0xFF059669),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    Color(0xFFE11D48),
    Color(0xFF0D9488),
  ];

  static const _paletteDark = [
    Color(0xFF93C5FD),
    Color(0xFF86EFAC),
    Color(0xFFC4B5FD),
    Color(0xFFFCD34D),
    Color(0xFFFDA4AF),
    Color(0xFF5EEAD4),
  ];
}

class CustomCategory {
  final String id;
  final String name;
  final int colorIndex;

  const CustomCategory({
    required this.id,
    required this.name,
    this.colorIndex = 0,
  });

  static int get paletteCount => 6;

  static Color accentFor(int index, bool isDark) {
    final safe = index % 6;
    final list = isDark
        ? TodoCategoryX._paletteDark
        : TodoCategoryX._paletteLight;
    return list[safe < 0 ? 0 : safe];
  }

  Color accentTint(bool isDark) => accentFor(colorIndex, isDark);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorIndex': colorIndex,
      };

  factory CustomCategory.fromJson(Map<String, dynamic> json) => CustomCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        colorIndex: json['colorIndex'] as int? ?? 0,
      );
}

enum TodoPriority {
  low,
  medium,
  high,
}

extension TodoPriorityX on TodoPriority {
  String label(AppStrings tr) {
    switch (this) {
      case TodoPriority.low:
        return tr.priorityLow;
      case TodoPriority.medium:
        return tr.priorityMedium;
      case TodoPriority.high:
        return tr.priorityHigh;
    }
  }
}

enum TodoDueWindow {
  today,
  tomorrow,
  thisWeek,
}

extension TodoDueWindowX on TodoDueWindow {
  String label(AppStrings tr) {
    switch (this) {
      case TodoDueWindow.today:
        return tr.dueToday;
      case TodoDueWindow.tomorrow:
        return tr.dueTomorrow;
      case TodoDueWindow.thisWeek:
        return tr.dueThisWeek;
    }
  }

  static TodoDueWindow fromDate(DateTime date, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    if (diff <= 0) return TodoDueWindow.today;
    if (diff == 1) return TodoDueWindow.tomorrow;
    return TodoDueWindow.thisWeek;
  }

  DateTime toDate({DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    switch (this) {
      case TodoDueWindow.today:
        return today;
      case TodoDueWindow.tomorrow:
        return today.add(const Duration(days: 1));
      case TodoDueWindow.thisWeek:
        return today.add(const Duration(days: 3));
    }
  }
}

class SubTask {
  final String id;
  final String titleEn;
  final String titleBn;
  final bool isDone;

  const SubTask({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    this.isDone = false,
  });

  String title(bool isBangla) => isBangla ? titleBn : titleEn;

  SubTask copyWith({
    String? id,
    String? titleEn,
    String? titleBn,
    bool? isDone,
  }) {
    return SubTask(
      id: id ?? this.id,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleBn': titleBn,
        'isDone': isDone,
      };

  factory SubTask.fromJson(Map<String, dynamic> json) => SubTask(
        id: json['id'] as String,
        titleEn: json['titleEn'] as String,
        titleBn: json['titleBn'] as String,
        isDone: json['isDone'] as bool? ?? false,
      );
}

class TodoItem {
  final String id;
  final String titleEn;
  final String titleBn;
  final String notesEn;
  final String notesBn;
  final TodoCategory category;
  final String? customCategoryId;
  final TodoPriority priority;
  final DateTime dueDate;
  final int? dueHour;
  final int? dueMinute;
  final bool isCompleted;
  final bool isStarred;
  final List<SubTask> subtasks;
  final DateTime createdAt;
  final DateTime? completedAt;

  const TodoItem({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    this.notesEn = '',
    this.notesBn = '',
    required this.category,
    this.customCategoryId,
    this.priority = TodoPriority.medium,
    required this.dueDate,
    this.dueHour,
    this.dueMinute,
    this.isCompleted = false,
    this.isStarred = false,
    this.subtasks = const [],
    required this.createdAt,
    this.completedAt,
  });

  String title(bool isBangla) => isBangla ? titleBn : titleEn;
  String notes(bool isBangla) => isBangla ? notesBn : notesEn;

  bool isDueToday({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return dueDate.year == ref.year &&
        dueDate.month == ref.month &&
        dueDate.day == ref.day;
  }

  int get completedSubtaskCount =>
      subtasks.where((element) => element.isDone).length;

  double get subtaskProgress {
    if (subtasks.isEmpty) return isCompleted ? 1.0 : 0.0;
    return completedSubtaskCount / subtasks.length;
  }

  TodoItem copyWith({
    String? id,
    String? titleEn,
    String? titleBn,
    String? notesEn,
    String? notesBn,
    TodoCategory? category,
    String? customCategoryId,
    bool clearCustomCategory = false,
    TodoPriority? priority,
    DateTime? dueDate,
    int? dueHour,
    int? dueMinute,
    bool clearTime = false,
    bool? isCompleted,
    bool? isStarred,
    List<SubTask>? subtasks,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return TodoItem(
      id: id ?? this.id,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      notesEn: notesEn ?? this.notesEn,
      notesBn: notesBn ?? this.notesBn,
      category: category ?? this.category,
      customCategoryId:
          clearCustomCategory ? null : (customCategoryId ?? this.customCategoryId),
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      dueHour: clearTime ? null : (dueHour ?? this.dueHour),
      dueMinute: clearTime ? null : (dueMinute ?? this.dueMinute),
      isCompleted: isCompleted ?? this.isCompleted,
      isStarred: isStarred ?? this.isStarred,
      subtasks: subtasks ?? this.subtasks,
      createdAt: createdAt ?? this.createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleBn': titleBn,
        'notesEn': notesEn,
        'notesBn': notesBn,
        'category': category.name,
        'customCategoryId': customCategoryId,
        'priority': priority.name,
        'dueDate': dueDate.toIso8601String(),
        'dueHour': dueHour,
        'dueMinute': dueMinute,
        'isCompleted': isCompleted,
        'isStarred': isStarred,
        'subtasks': subtasks.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
        id: json['id'] as String,
        titleEn: json['titleEn'] as String,
        titleBn: json['titleBn'] as String,
        notesEn: json['notesEn'] as String? ?? '',
        notesBn: json['notesBn'] as String? ?? '',
        category: TodoCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => TodoCategory.personal,
        ),
        customCategoryId: json['customCategoryId'] as String?,
        priority: TodoPriority.values.firstWhere(
          (e) => e.name == json['priority'],
          orElse: () => TodoPriority.medium,
        ),
        dueDate: DateTime.parse(json['dueDate'] as String),
        dueHour: json['dueHour'] as int?,
        dueMinute: json['dueMinute'] as int?,
        isCompleted: json['isCompleted'] as bool? ?? false,
        isStarred: json['isStarred'] as bool? ?? false,
        subtasks: (json['subtasks'] as List<dynamic>? ?? [])
            .map((e) => SubTask.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
      );
}

class AppNotification {
  final String id;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.createdAt,
    this.isRead = false,
  });

  String title(bool isBangla) => isBangla ? titleBn : titleEn;
  String body(bool isBangla) => isBangla ? bodyBn : bodyEn;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        titleEn: titleEn,
        titleBn: titleBn,
        bodyEn: bodyEn,
        bodyBn: bodyBn,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleBn': titleBn,
        'bodyEn': bodyEn,
        'bodyBn': bodyBn,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        titleEn: json['titleEn'] as String,
        titleBn: json['titleBn'] as String,
        bodyEn: json['bodyEn'] as String,
        bodyBn: json['bodyBn'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isRead: json['isRead'] as bool? ?? false,
      );
}
