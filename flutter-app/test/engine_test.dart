import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oomph_it/engines/progress_calculator.dart';
import 'package:oomph_it/engines/program_engine.dart';
import 'package:oomph_it/engines/session_adapter.dart';
import 'package:oomph_it/engines/substitution_engine.dart';
import 'package:oomph_it/models/catalog.dart';
import 'package:oomph_it/models/enums.dart';
import 'package:oomph_it/models/location.dart';
import 'package:oomph_it/models/profile.dart';
import 'package:oomph_it/models/program.dart';
import 'package:oomph_it/models/session.dart';

Future<ExerciseCatalog> _loadCatalog() async {
  final raw = File('assets/data/exercises.json').readAsStringSync();
  return ExerciseCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

UserProfile _profile({
  Goal goal = Goal.fatLoss,
  Experience experience = Experience.intermediate,
  int days = 3,
  int minutes = 30,
}) {
  return UserProfile(
    displayName: 'Test',
    goal: goal,
    experience: experience,
    daysPerWeek: days,
    sessionMinutes: minutes,
    unitSystem: UnitSystem.kg,
    limitations: const [],
    timezone: 'UTC',
    onboardingCompletedAt: DateTime.now(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ExerciseCatalog catalog;
  late List<LocationProfile> locations;

  setUpAll(() async {
    catalog = await _loadCatalog();
    locations = LocationProfile.defaults();
  });

  test('bundled catalog is complete and usable', () {
    expect(catalog.exercises, hasLength(91));
    expect(catalog.bySlug('back-squat'), isNotNull);
    expect(catalog.bySlug('barbell-bench-press'), isNotNull);
    expect(catalog.bySlug('plank'), isNotNull);
  });

  test('program engine respects every location and keeps valid ranges', () {
    final profile = _profile();
    final engine = ProgramEngine(catalog);

    for (final location in locations) {
      final result = engine.generate(profile: profile, location: location);
      expect(result.program.days, hasLength(12));

      for (final day in result.program.days) {
        expect(day.exercises, isNotEmpty);
        expect(day.exercises.any((exercise) => exercise.block == 'main'), isTrue);
        for (final planned in day.exercises) {
          final exercise = catalog.exerciseFor(planned.exerciseSlug);
          expect(
            exercise.isAvailableAt(location.equipment),
            isTrue,
            reason:
                '${exercise.name} should be available at ${location.name}',
          );
          expect(planned.repMin, inInclusiveRange(1, 600));
          expect(planned.repMax, inInclusiveRange(1, 600));
          expect(planned.repMax, greaterThanOrEqualTo(planned.repMin));
          expect(planned.sets, inInclusiveRange(1, 10));
        }
      }
    }
  });

  test('substitution engine finds equipment-compatible, related movements', () {
    final target = catalog.exerciseFor('barbell-bench-press');
    final travel = locations.firstWhere(
      (location) => location.type == LocationType.travel,
    );
    final options = SubstitutionEngine(catalog).findSubstitutes(
      target,
      availableEquipment: travel.equipment,
      experience: Experience.intermediate,
      limitations: const [],
    );

    expect(options, isNotEmpty);
    expect(options.first.exercise.slug, isNot(target.slug));
    for (final option in options) {
      expect(option.exercise.isAvailableAt(travel.equipment), isTrue);
      expect(
        option.exercise.family == target.family ||
            option.exercise.pattern == target.pattern,
        isTrue,
      );
    }
  });

  test('session adapter keeps a barbell plan trainable while travelling', () {
    final gym = locations.firstWhere((location) => location.type == LocationType.gym);
    final travel =
        locations.firstWhere((location) => location.type == LocationType.travel);
    final profile = _profile();
    final target = catalog.exerciseFor('barbell-bench-press');

    final day = ProgramDay(
      id: 'day-1',
      weekNumber: 1,
      dayIndex: 0,
      focus: 'Upper Body',
      estimatedMinutes: 30,
      exercises: [
        PlannedExercise(
          exerciseSlug: target.slug,
          position: 0,
          block: 'main',
          sets: 3,
          repMin: 5,
          repMax: 8,
          restSeconds: 120,
        ),
      ],
    );

    final gymAdapted = SessionAdapter(
      catalog: catalog,
      substitutionEngine: SubstitutionEngine(catalog),
    ).adapt(day: day, location: gym, profile: profile);
    expect(gymAdapted.exercises.single.isSubstituted, isFalse);

    final travelAdapted = SessionAdapter(
      catalog: catalog,
      substitutionEngine: SubstitutionEngine(catalog),
    ).adapt(day: day, location: travel, profile: profile);
    final adapted = travelAdapted.exercises.single;

    expect(adapted.isSubstituted, isTrue);
    expect(adapted.planned.substitutedFor, target.slug);
    expect(adapted.exercise.isAvailableAt(travel.equipment), isTrue);
    expect(travelAdapted.hasAdaptations, isTrue);
  });

  test('progress calculator uses completed working sets only', () {
    final session = WorkoutSessionRecord(
      id: 'session-1',
      startedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      completedAt: DateTime.now(),
      locationName: 'Gym',
      durationSeconds: 1800,
      sets: const [
        SetRecord(
          exerciseSlug: 'back-squat',
          setNumber: 1,
          weightKg: 50,
          reps: 5,
        ),
        SetRecord(
          exerciseSlug: 'back-squat',
          setNumber: 2,
          weightKg: 50,
          reps: 5,
        ),
        SetRecord(
          exerciseSlug: 'back-squat',
          setNumber: 3,
          weightKg: 80,
          reps: 5,
          isWarmup: true,
        ),
      ],
    );

    final summary = ProgressCalculator(catalog).calculate([session]);
    expect(summary.totals.sessions, 1);
    expect(summary.totals.completedSets, 2);
    expect(summary.totals.reps, 10);
    expect(summary.totals.volumeKg, 500);
    expect(summary.totals.minutes, 30);
    expect(summary.weekly.last.sessions, 1);
    expect(summary.recentPrs.single.name, 'Back Squat');
  });

  test('short completed sessions still show one minute', () {
    final session = WorkoutSessionRecord(
      id: 'session-short',
      startedAt: DateTime.now().subtract(const Duration(seconds: 20)),
      completedAt: DateTime.now(),
      locationName: 'Home',
      durationSeconds: 20,
      sets: const [],
    );

    final summary = ProgressCalculator(catalog).calculate([session]);
    expect(summary.totals.minutes, 1);
    expect(summary.thisWeek.minutes, 1);
  });
}
