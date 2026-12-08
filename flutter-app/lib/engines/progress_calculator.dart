import '../models/catalog.dart';
import '../models/progress.dart';
import '../models/session.dart';

class ProgressCalculator {
  const ProgressCalculator(this.catalog);

  final ExerciseCatalog catalog;

  ProgressSummary calculate(List<WorkoutSessionRecord> sessions) {
    final completed = sessions
        .where((session) => session.completedAt != null)
        .toList(growable: false);
    final allSets = completed
        .expand((session) => session.sets)
        .where((set) => set.completed && !set.isWarmup)
        .toList(growable: false);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final thisWeekStart = _startOfWeek(today);
    final thisWeekSessions = completed
        .where((session) => !session.completedAt!.isBefore(thisWeekStart))
        .toList(growable: false);
    final thisWeekSets = thisWeekSessions
        .expand((session) => session.sets)
        .where((set) => set.completed && !set.isWarmup)
        .toList(growable: false);

    final weekly = List.generate(8, (index) {
      final weekStart = thisWeekStart.subtract(Duration(days: 7 * (7 - index)));
      final weekEnd = weekStart.add(const Duration(days: 7));
      final weekSessions = completed.where((session) {
        final date = session.completedAt!;
        return !date.isBefore(weekStart) && date.isBefore(weekEnd);
      }).toList(growable: false);
      final weekSets = weekSessions
          .expand((session) => session.sets)
          .where((set) => set.completed && !set.isWarmup);

      return WeekProgress(
        weekStart: weekStart,
        sessions: weekSessions.length,
        minutes: _minutes(
          weekSessions.fold<int>(
            0,
            (total, session) => total + session.durationSeconds,
          ),
        ),
        volumeKg: _round(weekSets.fold<double>(0, (total, set) => total + set.volumeKg)),
      );
    });

    final grouped = <String, List<SetRecord>>{};
    for (final set in allSets) {
      grouped.putIfAbsent(set.exerciseSlug, () => []).add(set);
    }

    final top = grouped.entries.map((entry) {
      final exercise = catalog.bySlug(entry.key);
      final sets = entry.value;
      final volume = sets.fold<double>(0, (total, set) => total + set.volumeKg);
      final bestWeight =
          sets.fold<double>(0, (best, set) => (set.weightKg ?? 0) > best ? set.weightKg! : best);
      final bestReps =
          sets.fold<int>(0, (best, set) => (set.reps ?? 0) > best ? set.reps! : best);
      return ExerciseProgress(
        slug: entry.key,
        name: exercise?.name ?? entry.key,
        sets: sets.length,
        volumeKg: _round(volume),
        bestWeightKg: _round(bestWeight),
        bestReps: bestReps,
      );
    }).toList(growable: false)
      ..sort((a, b) {
        final aScore = a.volumeKg > 0 ? a.volumeKg : a.sets * 10 + a.bestReps.toDouble();
        final bScore = b.volumeKg > 0 ? b.volumeKg : b.sets * 10 + b.bestReps.toDouble();
        return bScore.compareTo(aScore);
      });

    final prCandidates = <String, PersonalRecord>{};
    for (final session in completed) {
      for (final set in session.sets) {
        if (!set.completed || set.isWarmup || (set.weightKg ?? 0) <= 0) {
          continue;
        }
        final current = prCandidates[set.exerciseSlug];
        if (current == null || set.weightKg! > current.value) {
          prCandidates[set.exerciseSlug] = PersonalRecord(
            slug: set.exerciseSlug,
            name: catalog.bySlug(set.exerciseSlug)?.name ?? set.exerciseSlug,
            type: 'weight',
            value: _round(set.weightKg!),
            reps: set.reps ?? 0,
            achievedAt: session.completedAt!,
          );
        }
      }
    }

    final recentPrs = prCandidates.values
        .where((pr) => pr.achievedAt.isAfter(today.subtract(const Duration(days: 30))))
        .toList(growable: false)
      ..sort((a, b) => b.achievedAt.compareTo(a.achievedAt));

    return ProgressSummary(
      totals: ProgressTotals(
        sessions: completed.length,
        completedSets: allSets.length,
        volumeKg: _round(allSets.fold<double>(0, (total, set) => total + set.volumeKg)),
        reps: allSets.fold<int>(0, (total, set) => total + (set.reps ?? 0)),
        minutes: _minutes(
          completed.fold<int>(
            0,
            (total, session) => total + session.durationSeconds,
          ),
        ),
      ),
      thisWeek: ProgressTotals(
        sessions: thisWeekSessions.length,
        completedSets: thisWeekSets.length,
        volumeKg: _round(thisWeekSets.fold<double>(0, (total, set) => total + set.volumeKg)),
        reps: thisWeekSets.fold<int>(0, (total, set) => total + (set.reps ?? 0)),
        minutes: _minutes(
          thisWeekSessions.fold<int>(
            0,
            (total, session) => total + session.durationSeconds,
          ),
        ),
      ),
      streakDays: _streak(completed, today),
      weekly: weekly,
      topExercises: top.take(5).toList(growable: false),
      recentPrs: recentPrs.take(5).toList(growable: false),
    );
  }

  int _streak(List<WorkoutSessionRecord> sessions, DateTime today) {
    final days = sessions
        .map((session) {
          final date = session.completedAt!;
          return DateTime(date.year, date.month, date.day);
        })
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    if (days.isEmpty) {
      return 0;
    }

    var cursor = today;
    if (days.first == today.subtract(const Duration(days: 1))) {
      cursor = today.subtract(const Duration(days: 1));
    } else if (days.first != today) {
      return 0;
    }

    var streak = 0;
    for (final day in days) {
      if (day == cursor) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else if (day.isBefore(cursor)) {
        break;
      }
    }
    return streak;
  }

  DateTime _startOfWeek(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  int _minutes(int seconds) {
    if (seconds <= 0) {
      return 0;
    }
    final rounded = (seconds / 60).round();
    return rounded == 0 ? 1 : rounded;
  }

  double _round(double value) => (value * 10).roundToDouble() / 10;
}
