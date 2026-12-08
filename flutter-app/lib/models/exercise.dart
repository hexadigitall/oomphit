import 'enums.dart';

class Exercise {
  const Exercise({
    required this.slug,
    required this.name,
    required this.summary,
    required this.pattern,
    required this.family,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.equipment,
    required this.level,
    required this.impact,
    required this.isUnilateral,
    required this.steps,
    required this.cues,
    required this.mistakes,
    required this.safetyNote,
    required this.tags,
    required this.contraindications,
    required this.contentVersion,
  });

  final String slug;
  final String name;
  final String summary;
  final String pattern;
  final String family;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> equipment;
  final Level level;
  final Impact impact;
  final bool isUnilateral;
  final List<String> steps;
  final List<String> cues;
  final List<String> mistakes;
  final String safetyNote;
  final List<String> tags;
  final List<String> contraindications;
  final int contentVersion;

  static const Set<String> _timedSlugs = {
    'plank',
    'knee-plank',
    'side-plank',
    'hollow-body-hold',
    'bear-plank',
    'wall-sit',
    'superman',
  };

  bool get isTimed {
    return family == 'mobility' ||
        family == 'carry' ||
        pattern == 'cardio' ||
        _timedSlugs.contains(slug);
  }

  bool isAvailableAt(Iterable<String> availableEquipment) {
    final available = availableEquipment.toSet();
    return equipment.every(
      (item) => item == EquipmentType.bodyweight.apiValue || available.contains(item),
    );
  }

  bool hasContraindication(Iterable<String> limitations) {
    final blocked = limitations.toSet();
    return contraindications.any(blocked.contains);
  }

  String get equipmentText {
    final labels = equipment
        .where((item) => item != EquipmentType.bodyweight.apiValue)
        .map(equipmentLabel)
        .toList();
    return labels.isEmpty ? 'Bodyweight' : labels.join(', ');
  }

  String get primaryMuscleText {
    if (primaryMuscles.isEmpty) {
      return '';
    }
    return primaryMuscles.map(_prettyMuscle).join(', ');
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      slug: json['slug'] as String,
      name: json['name'] as String,
      summary: json['summary'] as String? ?? '',
      pattern: json['pattern'] as String? ?? 'core',
      family: json['family'] as String? ?? 'core_anti_extension',
      primaryMuscles: _strings(json['primary_muscles']),
      secondaryMuscles: _strings(json['secondary_muscles']),
      equipment: _strings(json['equipment']),
      level: Level.fromApi(json['level'] as String?),
      impact: Impact.fromApi(json['impact'] as String?),
      isUnilateral: json['is_unilateral'] as bool? ?? false,
      steps: _strings(json['steps']),
      cues: _strings(json['cues']),
      mistakes: _strings(json['mistakes']),
      safetyNote: json['safety_note'] as String? ?? '',
      tags: _strings(json['tags']),
      contraindications: _strings(json['contraindications']),
      contentVersion: json['content_version'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slug': slug,
      'name': name,
      'summary': summary,
      'pattern': pattern,
      'family': family,
      'primary_muscles': primaryMuscles,
      'secondary_muscles': secondaryMuscles,
      'equipment': equipment,
      'level': level.apiValue,
      'impact': impact.apiValue,
      'is_unilateral': isUnilateral,
      'steps': steps,
      'cues': cues,
      'mistakes': mistakes,
      'safety_note': safetyNote,
      'tags': tags,
      'contraindications': contraindications,
      'content_version': contentVersion,
    };
  }

  static List<String> _strings(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toList(growable: false);
    }
    return const [];
  }

  static String _prettyMuscle(String value) {
    switch (value) {
      case 'lower_back':
        return 'lower back';
      case 'upper_back':
        return 'upper back';
      case 'rear_delts':
        return 'rear delts';
      case 'hip_flexors':
        return 'hip flexors';
      default:
        return value;
    }
  }
}
