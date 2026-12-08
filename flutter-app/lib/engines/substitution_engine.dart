import '../models/catalog.dart';
import '../models/enums.dart';
import '../models/exercise.dart';
import '../utils/movement.dart';

class SubstituteOption {
  const SubstituteOption({
    required this.exercise,
    required this.reason,
    required this.score,
  });

  final Exercise exercise;
  final String reason;
  final int score;
}

class SubstitutionEngine {
  const SubstitutionEngine(this.catalog);

  final ExerciseCatalog catalog;

  List<SubstituteOption> findSubstitutes(
    Exercise target, {
    required List<String> availableEquipment,
    required Experience experience,
    required List<String> limitations,
    Set<String> excludeSlugs = const {},
    int limit = 6,
  }) {
    final candidates = catalog.exercises.where((exercise) {
      if (exercise.slug == target.slug || excludeSlugs.contains(exercise.slug)) {
        return false;
      }
      if (!exercise.isAvailableAt(availableEquipment)) {
        return false;
      }
      if (exercise.level.rank > experience.rank + 1) {
        return false;
      }
      if (exercise.hasContraindication(limitations)) {
        return false;
      }
      return exercise.family == target.family ||
          exercise.pattern == target.pattern;
    }).map((exercise) {
      return SubstituteOption(
        exercise: exercise,
        reason: _reasonFor(target, exercise),
        score: _score(target, exercise),
      );
    }).toList()
      ..sort((a, b) {
        final score = b.score.compareTo(a.score);
        if (score != 0) {
          return score;
        }
        return a.exercise.name.compareTo(b.exercise.name);
      });

    return candidates.take(limit).toList(growable: false);
  }

  int _score(Exercise target, Exercise candidate) {
    var score = 0;

    if (candidate.family == target.family) {
      score += 70;
    }
    if (candidate.pattern == target.pattern) {
      score += 30;
    }
    if (candidate.isTimed == target.isTimed) {
      score += 12;
    }

    final muscleOverlap = candidate.primaryMuscles
        .where(target.primaryMuscles.contains)
        .length;
    score += muscleOverlap * 14;

    final levelGap = (candidate.level.rank - target.level.rank).abs();
    score += 18 - (levelGap * 8);

    score += (4 - candidate.equipment.length).clamp(0, 4) * 2;

    final targetMuscles = target.primaryMuscles.join(',');
    score += stableHash('${target.slug}:${candidate.slug}:$targetMuscles') % 10;

    return score;
  }

  String _reasonFor(Exercise target, Exercise candidate) {
    if (candidate.family == target.family &&
        candidate.primaryMuscles.any(target.primaryMuscles.contains)) {
      return 'Keeps the ${patternLabel(target.pattern)} pattern and trains the same area.';
    }
    if (candidate.family == target.family) {
      return 'Same ${familyLabel(target.family)} family, different setup.';
    }
    if (candidate.pattern == target.pattern) {
      return 'Keeps your ${patternLabel(target.pattern)} pattern.';
    }
    return 'A close match for the movement you planned.';
  }
}
