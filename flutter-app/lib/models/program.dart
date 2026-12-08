import 'enums.dart';

class ProgramPlan {
  const ProgramPlan({
    required this.id,
    required this.goal,
    required this.level,
    required this.daysPerWeek,
    required this.sessionMinutes,
    required this.currentWeek,
    required this.totalWeeks,
    required this.startedOn,
    required this.status,
    required this.days,
    this.meta,
  });

  final String id;
  final Goal goal;
  final Experience level;
  final int daysPerWeek;
  final int sessionMinutes;
  final int currentWeek;
  final int totalWeeks;
  final DateTime startedOn;
  final String status;
  final List<ProgramDay> days;
  final Map<String, dynamic>? meta;

  List<ProgramDay> daysForWeek(int week) {
    return days.where((day) => day.weekNumber == week).toList(growable: false)
      ..sort((a, b) => a.dayIndex.compareTo(b.dayIndex));
  }

  ProgramDay? nextIncompleteDay(Set<String> completedDayIds) {
    final weeks = days.map((day) => day.weekNumber).toSet().toList()..sort();
    for (final week in weeks) {
      for (final day in daysForWeek(week)) {
        if (!completedDayIds.contains(day.id)) {
          return day;
        }
      }
    }
    return null;
  }

  bool isDayComplete(ProgramDay day, Set<String> completedDayIds) {
    return completedDayIds.contains(day.id);
  }

  int completedCount(Set<String> completedDayIds) {
    return days.where((day) => completedDayIds.contains(day.id)).length;
  }

  ProgramPlan copyWith({
    int? currentWeek,
    String? status,
    List<ProgramDay>? days,
    Map<String, dynamic>? meta,
  }) {
    return ProgramPlan(
      id: id,
      goal: goal,
      level: level,
      daysPerWeek: daysPerWeek,
      sessionMinutes: sessionMinutes,
      currentWeek: currentWeek ?? this.currentWeek,
      totalWeeks: totalWeeks,
      startedOn: startedOn,
      status: status ?? this.status,
      days: days ?? this.days,
      meta: meta ?? this.meta,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'client_id': id,
      'goal': goal.apiValue,
      'level': level.apiValue,
      'days_per_week': daysPerWeek,
      'session_minutes': sessionMinutes,
      'current_week': currentWeek,
      'total_weeks': totalWeeks,
      'started_on': _dateOnly(startedOn),
      'status': status,
      'meta': meta,
      'days': days.map((day) => day.toApiJson()).toList(),
    };
  }

  factory ProgramPlan.fromJson(Map<String, dynamic> json) {
    return ProgramPlan(
      id: (json['client_id'] ?? json['id']) as String,
      goal: Goal.fromApi(json['goal'] as String?),
      level: Experience.fromApi(json['level'] as String?),
      daysPerWeek: (json['days_per_week'] as num?)?.toInt() ?? 3,
      sessionMinutes: (json['session_minutes'] as num?)?.toInt() ?? 30,
      currentWeek: (json['current_week'] as num?)?.toInt() ?? 1,
      totalWeeks: (json['total_weeks'] as num?)?.toInt() ?? 4,
      startedOn:
          DateTime.tryParse(json['started_on'] as String? ?? '') ?? DateTime.now(),
      status: json['status'] as String? ?? 'active',
      meta: (json['meta'] as Map?)?.cast<String, dynamic>(),
      days: (json['days'] as List?)
              ?.whereType<Map>()
              .map((item) => ProgramDay.fromJson(item.cast<String, dynamic>()))
              .toList(growable: false) ??
          const [],
    );
  }

  static String _dateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class ProgramDay {
  const ProgramDay({
    required this.id,
    required this.weekNumber,
    required this.dayIndex,
    required this.focus,
    required this.estimatedMinutes,
    required this.exercises,
  });

  final String id;
  final int weekNumber;
  final int dayIndex;
  final String focus;
  final int estimatedMinutes;
  final List<PlannedExercise> exercises;

  String get label => 'Day ${dayIndex + 1}';

  int get totalSets =>
      exercises.fold(0, (total, exercise) => total + exercise.sets);

  bool get hasWarmup => exercises.any((exercise) => exercise.block == 'warmup');

  ProgramDay copyWith({
    int? weekNumber,
    int? dayIndex,
    String? focus,
    int? estimatedMinutes,
    List<PlannedExercise>? exercises,
  }) {
    return ProgramDay(
      id: id,
      weekNumber: weekNumber ?? this.weekNumber,
      dayIndex: dayIndex ?? this.dayIndex,
      focus: focus ?? this.focus,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'client_id': id,
      'week_number': weekNumber,
      'day_index': dayIndex,
      'focus': focus,
      'estimated_minutes': estimatedMinutes,
      'exercises': exercises.map((exercise) => exercise.toApiJson()).toList(),
    };
  }

  factory ProgramDay.fromJson(Map<String, dynamic> json) {
    return ProgramDay(
      id: (json['client_id'] ?? json['id']) as String,
      weekNumber: (json['week_number'] as num?)?.toInt() ?? 1,
      dayIndex: (json['day_index'] as num?)?.toInt() ?? 0,
      focus: json['focus'] as String? ?? 'Full Body',
      estimatedMinutes: (json['estimated_minutes'] as num?)?.toInt() ?? 30,
      exercises: (json['exercises'] as List?)
              ?.whereType<Map>()
              .map((item) =>
                  PlannedExercise.fromJson(item.cast<String, dynamic>()))
              .toList(growable: false) ??
          const [],
    );
  }
}

class PlannedExercise {
  const PlannedExercise({
    required this.exerciseSlug,
    required this.position,
    required this.block,
    required this.sets,
    required this.repMin,
    required this.repMax,
    required this.restSeconds,
    this.rpe,
    this.notes,
    this.substitutedFor,
  });

  final String exerciseSlug;
  final int position;
  final String block;
  final int sets;
  final int repMin;
  final int repMax;
  final int restSeconds;
  final int? rpe;
  final String? notes;
  final String? substitutedFor;

  bool get isWarmup => block == 'warmup';
  bool get isFinisher => block == 'finisher';

  PlannedExercise copyWith({
    String? exerciseSlug,
    int? position,
    String? block,
    int? sets,
    int? repMin,
    int? repMax,
    int? restSeconds,
    int? rpe,
    String? notes,
    String? substitutedFor,
  }) {
    return PlannedExercise(
      exerciseSlug: exerciseSlug ?? this.exerciseSlug,
      position: position ?? this.position,
      block: block ?? this.block,
      sets: sets ?? this.sets,
      repMin: repMin ?? this.repMin,
      repMax: repMax ?? this.repMax,
      restSeconds: restSeconds ?? this.restSeconds,
      rpe: rpe ?? this.rpe,
      notes: notes ?? this.notes,
      substitutedFor: substitutedFor ?? this.substitutedFor,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'exercise_slug': exerciseSlug,
      'position': position,
      'block': block,
      'sets': sets,
      'rep_min': repMin,
      'rep_max': repMax,
      'rest_seconds': restSeconds,
      'rpe': rpe,
      'notes': notes,
      'substituted_for': substitutedFor,
    };
  }

  factory PlannedExercise.fromJson(Map<String, dynamic> json) {
    return PlannedExercise(
      exerciseSlug: json['exercise_slug'] as String? ?? '',
      position: (json['position'] as num?)?.toInt() ?? 0,
      block: json['block'] as String? ?? 'main',
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      repMin: (json['rep_min'] as num?)?.toInt() ?? 8,
      repMax: (json['rep_max'] as num?)?.toInt() ?? 12,
      restSeconds: (json['rest_seconds'] as num?)?.toInt() ?? 60,
      rpe: (json['rpe'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      substitutedFor: json['substituted_for'] as String?,
    );
  }
}
