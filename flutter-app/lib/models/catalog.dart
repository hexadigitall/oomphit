import 'enums.dart';
import 'exercise.dart';

class ExerciseCatalog {
  ExerciseCatalog({
    required this.version,
    required this.exercises,
  }) : _bySlug = {for (final exercise in exercises) exercise.slug: exercise};

  final int version;
  final List<Exercise> exercises;
  final Map<String, Exercise> _bySlug;

  Exercise? bySlug(String slug) => _bySlug[slug];

  Exercise exerciseFor(String slug) {
    final exercise = _bySlug[slug];
    if (exercise == null) {
      throw StateError('Exercise "$slug" is missing from the catalog.');
    }
    return exercise;
  }

  List<Exercise> availableAt(
    Iterable<String> equipment, {
    Experience experience = Experience.advanced,
    Iterable<String> limitations = const [],
    Iterable<String>? families,
  }) {
    final familyFilter = families?.toSet();
    return exercises.where((exercise) {
      if (!exercise.isAvailableAt(equipment)) {
        return false;
      }
      if (exercise.level.rank > experience.rank + 1) {
        return false;
      }
      if (exercise.hasContraindication(limitations)) {
        return false;
      }
      if (familyFilter != null && !familyFilter.contains(exercise.family)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  factory ExerciseCatalog.fromJson(Map<String, dynamic> json) {
    final exercises = (json['exercises'] as List?)
            ?.whereType<Map>()
            .map((item) => Exercise.fromJson(item.cast<String, dynamic>()))
            .toList(growable: false) ??
        const <Exercise>[];

    return ExerciseCatalog(
      version: (json['version'] as num?)?.toInt() ?? 1,
      exercises: exercises,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
    };
  }
}
