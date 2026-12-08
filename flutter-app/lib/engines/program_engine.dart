import 'dart:math';

import 'package:uuid/uuid.dart';

import '../models/catalog.dart';
import '../models/enums.dart';
import '../models/exercise.dart';
import '../models/location.dart';
import '../models/profile.dart';
import '../models/program.dart';
import '../utils/movement.dart';

class ProgramEngineResult {
  const ProgramEngineResult({required this.program, required this.warnings});

  final ProgramPlan program;
  final List<String> warnings;
}

class ProgramEngine {
  ProgramEngine(this.catalog);

  final ExerciseCatalog catalog;
  final Uuid _uuid = const Uuid();

  static const int engineVersion = 1;

  ProgramEngineResult generate({
    required UserProfile profile,
    required LocationProfile location,
    int totalWeeks = 4,
    DateTime? startedOn,
  }) {
    final daysPerWeek = profile.daysPerWeek.clamp(2, 5);
    final templates = _templates(profile.goal, daysPerWeek);
    final start = startedOn ?? DateTime.now();
    final warnings = <String>{};
    final days = <ProgramDay>[];

    for (var week = 1; week <= totalWeeks; week++) {
      for (var dayIndex = 0; dayIndex < templates.length; dayIndex++) {
        final template = templates[dayIndex];
        final random = Random(stableHash(
          '${profile.goal.apiValue}|${profile.experience.apiValue}|'
          '${profile.sessionMinutes}|${location.id}|$week|$dayIndex',
        ));
        final used = <String>{};
        final exercises = <PlannedExercise>[];
        var position = 0;

        if (profile.goal != Goal.mobility) {
          final warmupCount = profile.sessionMinutes >= 30 ? 2 : 1;
          for (var i = 0; i < warmupCount; i++) {
            final exercise = _pick(
              family: 'mobility',
              used: used,
              random: random,
              location: location,
              profile: profile,
              warnings: warnings,
            );
            if (exercise == null) {
              break;
            }
            used.add(exercise.slug);
            exercises.add(_prescribe(
              exercise: exercise,
              position: position++,
              block: 'warmup',
              goal: profile.goal,
              experience: profile.experience,
              week: week,
            ));
          }
        }

        final mainCount = _mainCount(profile.goal, profile.sessionMinutes);
        final mainFamilies = template.families.take(mainCount);

        for (final family in mainFamilies) {
          final exercise = _pick(
            family: family,
            used: used,
            random: random,
            location: location,
            profile: profile,
            warnings: warnings,
          );
          if (exercise == null) {
            continue;
          }
          used.add(exercise.slug);
          exercises.add(_prescribe(
            exercise: exercise,
            position: position++,
            block: 'main',
            goal: profile.goal,
            experience: profile.experience,
            week: week,
          ));
        }

        if (!template.families.contains('core')) {
          final core = _pick(
            family: 'core',
            used: used,
            random: random,
            location: location,
            profile: profile,
            warnings: warnings,
          );
          if (core != null) {
            used.add(core.slug);
            exercises.add(_prescribe(
              exercise: core,
              position: position++,
              block: 'main',
              goal: profile.goal,
              experience: profile.experience,
              week: week,
            ));
          }
        }

        final wantsFinisher = profile.goal == Goal.fatLoss ||
            (profile.goal == Goal.generalHealth && profile.sessionMinutes >= 30);

        if (wantsFinisher) {
          final finisher = _pick(
            family: 'cardio',
            used: used,
            random: random,
            location: location,
            profile: profile,
            warnings: warnings,
          );
          if (finisher != null) {
            used.add(finisher.slug);
            exercises.add(_prescribe(
              exercise: finisher,
              position: position++,
              block: 'finisher',
              goal: profile.goal,
              experience: profile.experience,
              week: week,
            ));
          }
        }

        if (profile.sessionMinutes >= 45 && profile.goal != Goal.mobility) {
          final cooldown = _pick(
            family: 'mobility',
            used: used,
            random: random,
            location: location,
            profile: profile,
            warnings: warnings,
          );
          if (cooldown != null) {
            used.add(cooldown.slug);
            exercises.add(_prescribe(
              exercise: cooldown,
              position: position++,
              block: 'cooldown',
              goal: profile.goal,
              experience: profile.experience,
              week: week,
            ));
          }
        }

        _fitToTime(exercises, profile.sessionMinutes, catalog);

        days.add(ProgramDay(
          id: _uuid.v4(),
          weekNumber: week,
          dayIndex: dayIndex,
          focus: template.focus,
          estimatedMinutes: _estimateMinutes(exercises, catalog),
          exercises: exercises,
        ));
      }
    }

    final program = ProgramPlan(
      id: _uuid.v4(),
      goal: profile.goal,
      level: profile.experience,
      daysPerWeek: daysPerWeek,
      sessionMinutes: profile.sessionMinutes,
      currentWeek: 1,
      totalWeeks: totalWeeks,
      startedOn: start,
      status: 'active',
      days: days,
      meta: {
        'engine_version': engineVersion,
        'generated_at': DateTime.now().toUtc().toIso8601String(),
        'location_id': location.id,
        'location_name': location.name,
        'equipment': location.equipment,
        'warnings': warnings.toList(),
      },
    );

    return ProgramEngineResult(
      program: program,
      warnings: warnings.toList(growable: false),
    );
  }

  int _mainCount(Goal goal, int minutes) {
    if (goal == Goal.mobility) {
      return minutes >= 30 ? 3 : 2;
    }
    if (goal == Goal.strength || goal == Goal.muscle) {
      if (minutes >= 45) {
        return 4;
      }
      if (minutes >= 30) {
        return 3;
      }
      return 2;
    }
    if (minutes >= 45) {
      return 5;
    }
    if (minutes >= 30) {
      return 4;
    }
    return 3;
  }

  List<_DayTemplate> _templates(Goal goal, int days) {
    if (goal == Goal.mobility) {
      return List.generate(
        days,
        (index) => _DayTemplate(
          'Mobility Flow ${String.fromCharCode(65 + index)}',
          const ['mobility', 'mobility', 'mobility'],
        ),
      );
    }

    const fullA = _DayTemplate('Full Body A', [
      'squat',
      'horizontal_push',
      'hinge',
      'horizontal_pull',
    ]);
    const fullB = _DayTemplate('Full Body B', [
      'lunge',
      'vertical_push',
      'hinge',
      'vertical_pull',
    ]);
    const fullC = _DayTemplate('Full Body C', [
      'squat',
      'horizontal_push',
      'horizontal_pull',
      'lunge',
    ]);
    const push = _DayTemplate('Push', [
      'horizontal_push',
      'vertical_push',
      'horizontal_push',
    ]);
    const pull = _DayTemplate('Pull', [
      'horizontal_pull',
      'vertical_pull',
      'horizontal_pull',
    ]);
    const legs = _DayTemplate('Legs', ['squat', 'hinge', 'lunge']);
    const upperA = _DayTemplate('Upper Body A', [
      'horizontal_push',
      'horizontal_pull',
      'vertical_push',
      'vertical_pull',
    ]);
    const upperB = _DayTemplate('Upper Body B', [
      'vertical_push',
      'horizontal_pull',
      'horizontal_push',
      'vertical_pull',
    ]);
    const lowerA = _DayTemplate('Lower Body A', ['squat', 'hinge', 'lunge']);
    const lowerB = _DayTemplate('Lower Body B', ['hinge', 'lunge', 'squat']);

    if (days == 2) {
      return [fullA, fullB];
    }
    if (days == 3) {
      if (goal == Goal.muscle) {
        return [push, pull, legs];
      }
      return [fullA, fullB, fullC];
    }
    if (days == 4) {
      return [upperA, lowerA, upperB, lowerB];
    }
    return [push, pull, legs, upperA, lowerB];
  }

  Exercise? _pick({
    required String family,
    required Set<String> used,
    required Random random,
    required LocationProfile location,
    required UserProfile profile,
    required Set<String> warnings,
  }) {
    var currentFamily = family;
    final tried = <String>{};

    while (true) {
      final candidates = catalog
          .availableAt(
            location.equipment,
            experience: profile.experience,
            limitations: profile.limitations,
            families: [currentFamily],
          )
          .where((exercise) => !used.contains(exercise.slug))
          .toList(growable: false);

      if (candidates.isNotEmpty) {
        if (currentFamily != family) {
          warnings.add(
            'We adapted a ${familyLabel(family)} movement to '
            '${familyLabel(currentFamily)} for your equipment.',
          );
        }
        return _choose(candidates, random, location, profile);
      }

      final fallback = _fallbacks[currentFamily];
      if (fallback == null || tried.contains(fallback)) {
        return null;
      }
      tried.add(currentFamily);
      currentFamily = fallback;
    }
  }

  Exercise _choose(
    List<Exercise> candidates,
    Random random,
    LocationProfile location,
    UserProfile profile,
  ) {
    final scored = candidates.map((exercise) {
      var score = 0;

      if (exercise.level.rank == profile.experience.rank) {
        score += 20;
      } else if (exercise.level.rank < profile.experience.rank) {
        score += 8;
      } else {
        score += 4;
      }

      final locationTag = location.type == LocationType.hotel
          ? 'hotel'
          : location.type.apiValue;
      if (exercise.tags.contains(locationTag) ||
          (location.type == LocationType.hotel &&
              exercise.tags.contains('travel'))) {
        score += 16;
      }

      score += (5 - exercise.equipment.length).clamp(0, 5);
      score += stableHash('${exercise.slug}:${location.id}') % 10;

      return (exercise: exercise, score: score);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final pool = scored.take(min(6, scored.length)).toList(growable: false);
    return pool[random.nextInt(pool.length)].exercise;
  }

  static const Map<String, String> _fallbacks = {
    'vertical_pull': 'horizontal_pull',
    'vertical_push': 'horizontal_push',
    'horizontal_pull': 'vertical_pull',
    'horizontal_push': 'vertical_push',
    'hinge': 'squat',
    'lunge': 'squat',
    'squat': 'lunge',
    'carry': 'core',
    'cardio': 'core',
    'mobility': 'core',
  };

  PlannedExercise _prescribe({
    required Exercise exercise,
    required int position,
    required String block,
    required Goal goal,
    required Experience experience,
    required int week,
  }) {
    var sets = 3;
    var repMin = 8;
    var repMax = 12;
    var rest = 60;
    String? notes;

    if (block == 'warmup' || block == 'cooldown') {
      sets = 1;
      repMin = 30;
      repMax = 45;
      rest = 0;
      notes = 'Easy pace. Own the range.';
    } else if (block == 'finisher') {
      sets = 1;
      repMin = 180;
      repMax = 300;
      rest = 0;
      notes = 'Steady pace. Keep breathing.';
    } else if (exercise.family == 'mobility') {
      sets = 2;
      repMin = 30;
      repMax = 45;
      rest = 15;
      notes = 'Move slowly and breathe.';
    } else if (exercise.pattern == 'core') {
      sets = experience == Experience.beginner ? 2 : 3;
      if (exercise.isTimed) {
        repMin = 30;
        repMax = 45;
      } else {
        repMin = goal == Goal.strength ? 8 : 10;
        repMax = goal == Goal.strength ? 10 : 15;
      }
      rest = 45;
    } else if (exercise.isTimed) {
      sets = goal == Goal.fatLoss ? 3 : 2;
      repMin = 30;
      repMax = 45;
      rest = 30;
    } else {
      switch (goal) {
        case Goal.strength:
          sets = experience == Experience.beginner ? 3 : 4;
          repMin = 4;
          repMax = 6;
          rest = 150;
        case Goal.muscle:
          sets = 3;
          repMin = 8;
          repMax = 12;
          rest = 75;
        case Goal.fatLoss:
          sets = 3;
          repMin = 12;
          repMax = 15;
          rest = 40;
        case Goal.generalHealth:
          sets = experience == Experience.beginner ? 2 : 3;
          repMin = 8;
          repMax = 12;
          rest = 60;
        case Goal.mobility:
          sets = 2;
          repMin = 30;
          repMax = 45;
          rest = 15;
      }
    }

    if (week == 2 && block == 'main') {
      if (exercise.isTimed) {
        repMin += 5;
        repMax += 5;
      } else {
        sets = (sets + 1).clamp(1, 5);
      }
    } else if (week == 3 && block == 'main') {
      if (exercise.isTimed) {
        repMin += 10;
        repMax += 10;
      } else {
        repMin += 1;
        repMax += 2;
      }
    } else if (week == 4) {
      if (block == 'main' && !exercise.isTimed) {
        sets = max(2, sets - 1);
        repMin = max(1, repMin - 2);
        repMax = max(repMin, repMax - 2);
      } else if (exercise.isTimed) {
        repMin = max(10, repMin - 5);
        repMax = max(repMin, repMax - 5);
      }
    }

    if (exercise.isUnilateral) {
      notes = notes == null ? 'Per side.' : '$notes Per side.';
    }

    int? rpe;
    if (block == 'main') {
      if (goal == Goal.strength || goal == Goal.muscle) {
        rpe = week == 4 ? 6 : (week == 1 ? 7 : 8);
      } else {
        rpe = week == 4 ? 5 : 7;
      }
    }

    return PlannedExercise(
      exerciseSlug: exercise.slug,
      position: position,
      block: block,
      sets: sets,
      repMin: repMin,
      repMax: repMax,
      restSeconds: rest,
      rpe: rpe,
      notes: notes,
    );
  }

  void _fitToTime(
    List<PlannedExercise> exercises,
    int targetMinutes,
    ExerciseCatalog catalog,
  ) {
    if (exercises.isEmpty) {
      return;
    }

    var guard = 0;
    while (_estimateMinutes(exercises, catalog) > targetMinutes * 1.25 &&
        guard < 30) {
      guard++;
      final adjustable = exercises
          .where((exercise) =>
              exercise.block == 'main' && exercise.sets > 2)
          .toList()
        ..sort((a, b) => b.sets.compareTo(a.sets));

      if (adjustable.isEmpty) {
        break;
      }

      final current = adjustable.first;
      final index = exercises.indexOf(current);
      exercises[index] = current.copyWith(sets: current.sets - 1);
    }
  }

  int _estimateMinutes(
    List<PlannedExercise> exercises,
    ExerciseCatalog catalog,
  ) {
    var seconds = 0;

    for (final planned in exercises) {
      final exercise = catalog.bySlug(planned.exerciseSlug);
      if (exercise == null) {
        continue;
      }
      final workSeconds =
          exercise.isTimed ? planned.repMax : planned.repMax * 4;
      seconds += planned.sets * (workSeconds + planned.restSeconds) + 20;
    }

    return max(10, (seconds / 60).round());
  }
}

class _DayTemplate {
  const _DayTemplate(this.focus, this.families);

  final String focus;
  final List<String> families;
}
