enum CompanionKind {
  chick,
  dog,
  cat,
  bunny,
  duck,
  bird,
  panda,
  fox,
}

extension CompanionKindX on CompanionKind {
  bool get startsAsEgg =>
      this == CompanionKind.chick ||
      this == CompanionKind.duck ||
      this == CompanionKind.bird;

  bool get isRunner =>
      this == CompanionKind.dog ||
      this == CompanionKind.cat ||
      this == CompanionKind.fox;

  bool get pecksFromPlate =>
      this == CompanionKind.chick ||
      this == CompanionKind.duck ||
      this == CompanionKind.bird;

  bool get drinksAtPond =>
      this == CompanionKind.dog ||
      this == CompanionKind.cat ||
      this == CompanionKind.fox ||
      this == CompanionKind.bunny ||
      this == CompanionKind.panda;

  FarmFoodType get preferredFood {
    switch (this) {
      case CompanionKind.chick:
      case CompanionKind.duck:
      case CompanionKind.bird:
      case CompanionKind.bunny:
      case CompanionKind.panda:
        return FarmFoodType.corn;
      case CompanionKind.dog:
      case CompanionKind.fox:
      case CompanionKind.cat:
        return FarmFoodType.bone;
    }
  }

  int stageIndexForProgress(double progress) {
    final p = (progress.clamp(0.0, 1.0) * 100).round();
    if (startsAsEgg) {
      if (p <= 0) return 0;
      if (p < 30) return 1;
      if (p < 60) return 2;
      if (p < 100) return 3;
      return 4;
    }
    if (p < 20) return 0;
    if (p < 45) return 1;
    if (p < 70) return 2;
    if (p < 100) return 3;
    return 4;
  }

  double previewProgressForStage(int stageIndex) {
    if (startsAsEgg) {
      switch (stageIndex) {
        case 0:
          return 0.0;
        case 1:
          return 0.20;
        case 2:
          return 0.45;
        case 3:
          return 0.78;
        default:
          return 1.0;
      }
    }
    switch (stageIndex) {
      case 0:
        return 0.08;
      case 1:
        return 0.30;
      case 2:
        return 0.55;
      case 3:
        return 0.78;
      default:
        return 1.0;
    }
  }
}

enum FarmSource {
  focus,
  dailyTasks,
}

enum FarmFoodType {
  corn,
  bone,
}

extension FarmFoodTypeX on FarmFoodType {
  bool eatenBy(CompanionKind kind) => kind.preferredFood == this;
}

class FarmResident {
  final String id;
  final CompanionKind kind;
  final FarmSource source;
  final DateTime joinedAt;
  final int mealsEaten;
  final DateTime? lastEggLaidAt;
  final bool hasUncollectedEgg;

  const FarmResident({
    required this.id,
    required this.kind,
    required this.source,
    required this.joinedAt,
    this.mealsEaten = 0,
    this.lastEggLaidAt,
    this.hasUncollectedEgg = false,
  });

  /// Returns remaining duration until this chicken lays its next 24h egg.
  Duration timeUntilNextEgg({DateTime? now}) {
    if (kind != CompanionKind.chick || hasUncollectedEgg) {
      return Duration.zero;
    }
    final ref = now ?? DateTime.now();
    final anchor = lastEggLaidAt ?? joinedAt;
    final nextAt = anchor.add(const Duration(hours: 24));
    final diff = nextAt.difference(ref);
    return diff.isNegative ? Duration.zero : diff;
  }

  FarmResident copyWith({
    int? mealsEaten,
    DateTime? lastEggLaidAt,
    bool? hasUncollectedEgg,
  }) {
    return FarmResident(
      id: id,
      kind: kind,
      source: source,
      joinedAt: joinedAt,
      mealsEaten: mealsEaten ?? this.mealsEaten,
      lastEggLaidAt: lastEggLaidAt ?? this.lastEggLaidAt,
      hasUncollectedEgg: hasUncollectedEgg ?? this.hasUncollectedEgg,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'source': source.name,
        'joinedAt': joinedAt.toIso8601String(),
        'mealsEaten': mealsEaten,
        'lastEggLaidAt': lastEggLaidAt?.toIso8601String(),
        'hasUncollectedEgg': hasUncollectedEgg,
      };

  factory FarmResident.fromJson(Map<String, dynamic> json) => FarmResident(
        id: json['id'] as String,
        kind: CompanionKind.values.firstWhere(
          (e) => e.name == json['kind'],
          orElse: () => CompanionKind.chick,
        ),
        source: FarmSource.values.firstWhere(
          (e) => e.name == json['source'],
          orElse: () => FarmSource.focus,
        ),
        joinedAt: DateTime.parse(json['joinedAt'] as String),
        mealsEaten: json['mealsEaten'] as int? ?? 0,
        lastEggLaidAt: json['lastEggLaidAt'] != null
            ? DateTime.parse(json['lastEggLaidAt'] as String)
            : null,
        hasUncollectedEgg: json['hasUncollectedEgg'] as bool? ?? false,
      );
}
