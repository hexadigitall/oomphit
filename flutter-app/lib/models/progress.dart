class ProgressTotals {
  const ProgressTotals({
    this.sessions = 0,
    this.completedSets = 0,
    this.volumeKg = 0,
    this.reps = 0,
    this.minutes = 0,
  });

  final int sessions;
  final int completedSets;
  final double volumeKg;
  final int reps;
  final int minutes;
}

class WeekProgress {
  const WeekProgress({
    required this.weekStart,
    required this.sessions,
    required this.minutes,
    required this.volumeKg,
  });

  final DateTime weekStart;
  final int sessions;
  final int minutes;
  final double volumeKg;
}

class ExerciseProgress {
  const ExerciseProgress({
    required this.slug,
    required this.name,
    required this.sets,
    required this.volumeKg,
    required this.bestWeightKg,
    required this.bestReps,
  });

  final String slug;
  final String name;
  final int sets;
  final double volumeKg;
  final double bestWeightKg;
  final int bestReps;
}

class PersonalRecord {
  const PersonalRecord({
    required this.slug,
    required this.name,
    required this.type,
    required this.value,
    required this.reps,
    required this.achievedAt,
  });

  final String slug;
  final String name;
  final String type;
  final double value;
  final int reps;
  final DateTime achievedAt;
}

class ProgressSummary {
  const ProgressSummary({
    required this.totals,
    required this.thisWeek,
    required this.streakDays,
    required this.weekly,
    required this.topExercises,
    required this.recentPrs,
  });

  final ProgressTotals totals;
  final ProgressTotals thisWeek;
  final int streakDays;
  final List<WeekProgress> weekly;
  final List<ExerciseProgress> topExercises;
  final List<PersonalRecord> recentPrs;

  bool get hasData => totals.sessions > 0;

  factory ProgressSummary.empty() {
    return const ProgressSummary(
      totals: ProgressTotals(),
      thisWeek: ProgressTotals(),
      streakDays: 0,
      weekly: [],
      topExercises: [],
      recentPrs: [],
    );
  }
}
