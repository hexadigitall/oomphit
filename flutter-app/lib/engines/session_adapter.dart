import '../models/catalog.dart';
import '../models/exercise.dart';
import '../models/location.dart';
import '../models/profile.dart';
import '../models/program.dart';
import 'substitution_engine.dart';

class AdaptedExercise {
  const AdaptedExercise({
    required this.planned,
    required this.exercise,
    required this.original,
    required this.isSubstituted,
    required this.missing,
    this.reason,
  });

  final PlannedExercise planned;
  final Exercise exercise;
  final Exercise original;
  final bool isSubstituted;
  final bool missing;
  final String? reason;
}

class AdaptedDay {
  const AdaptedDay({
    required this.day,
    required this.location,
    required this.exercises,
    required this.warnings,
    required this.estimatedMinutes,
  });

  final ProgramDay day;
  final LocationProfile location;
  final List<AdaptedExercise> exercises;
  final List<String> warnings;
  final int estimatedMinutes;

  bool get hasAdaptations =>
      exercises.any((exercise) => exercise.isSubstituted || exercise.missing);
}

class SessionAdapter {
  SessionAdapter({
    required this.catalog,
    required this.substitutionEngine,
  });

  final ExerciseCatalog catalog;
  final SubstitutionEngine substitutionEngine;

  AdaptedDay adapt({
    required ProgramDay day,
    required LocationProfile location,
    required UserProfile profile,
  }) {
    final used = <String>{};
    final warnings = <String>[];
    final adapted = <AdaptedExercise>[];

    for (final planned in day.exercises) {
      final original = catalog.bySlug(planned.exerciseSlug);
      if (original == null) {
        warnings.add('One exercise is unavailable in this content version.');
        continue;
      }

      if (original.isAvailableAt(location.equipment)) {
        adapted.add(AdaptedExercise(
          planned: planned,
          exercise: original,
          original: original,
          isSubstituted: false,
          missing: false,
        ));
        used.add(original.slug);
        continue;
      }

      final options = substitutesFor(
        original,
        location: location,
        profile: profile,
        excludeSlugs: used,
      );

      if (options.isEmpty) {
        warnings.add(
          'No equipment match for ${original.name} at ${location.name}. '
          'Swap or skip it during the workout.',
        );
        adapted.add(AdaptedExercise(
          planned: planned,
          exercise: original,
          original: original,
          isSubstituted: false,
          missing: true,
        ));
        used.add(original.slug);
        continue;
      }

      final option = options.first;
      final retargeted = _retarget(planned, original, option.exercise);
      adapted.add(AdaptedExercise(
        planned: retargeted.copyWith(substitutedFor: original.slug),
        exercise: option.exercise,
        original: original,
        isSubstituted: true,
        missing: false,
        reason: option.reason,
      ));
      used.add(option.exercise.slug);
    }

    return AdaptedDay(
      day: day,
      location: location,
      exercises: adapted,
      warnings: warnings,
      estimatedMinutes: _estimateMinutes(adapted, catalog),
    );
  }

  List<SubstituteOption> substitutesFor(
    Exercise target, {
    required LocationProfile location,
    required UserProfile profile,
    Set<String> excludeSlugs = const {},
  }) {
    return substitutionEngine.findSubstitutes(
      target,
      availableEquipment: location.equipment,
      experience: profile.experience,
      limitations: profile.limitations,
      excludeSlugs: excludeSlugs,
    );
  }

  PlannedExercise _retarget(
    PlannedExercise planned,
    Exercise original,
    Exercise substitute,
  ) {
    if (original.isTimed == substitute.isTimed) {
      return planned;
    }

    if (substitute.isTimed) {
      return planned.copyWith(
        repMin: 30,
        repMax: 45,
        restSeconds: 15,
        notes: 'Hold for 30-45 seconds.',
      );
    }

    return planned.copyWith(
      repMin: 8,
      repMax: 12,
      restSeconds: 60,
      notes: 'Use reps for this version.',
    );
  }

  int _estimateMinutes(List<AdaptedExercise> exercises, ExerciseCatalog catalog) {
    var seconds = 0;
    for (final adapted in exercises) {
      final planned = adapted.planned;
      final workSeconds =
          adapted.exercise.isTimed ? planned.repMax : planned.repMax * 4;
      seconds += planned.sets * (workSeconds + planned.restSeconds) + 20;
    }
    final minutes = (seconds / 60).round();
    return minutes < 10 ? 10 : minutes;
  }
}
