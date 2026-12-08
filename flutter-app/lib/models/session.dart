class SetRecord {
  const SetRecord({
    required this.exerciseSlug,
    required this.setNumber,
    this.substitutedFor,
    this.weightKg,
    this.reps,
    this.seconds,
    this.rpe,
    this.isWarmup = false,
    this.completed = true,
  });

  final String exerciseSlug;
  final String? substitutedFor;
  final int setNumber;
  final double? weightKg;
  final int? reps;
  final int? seconds;
  final int? rpe;
  final bool isWarmup;
  final bool completed;

  double get volumeKg => (weightKg ?? 0) * (reps ?? 0);

  SetRecord copyWith({
    double? weightKg,
    int? reps,
    int? seconds,
    int? rpe,
    bool? completed,
  }) {
    return SetRecord(
      exerciseSlug: exerciseSlug,
      substitutedFor: substitutedFor,
      setNumber: setNumber,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      seconds: seconds ?? this.seconds,
      rpe: rpe ?? this.rpe,
      isWarmup: isWarmup,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'exercise_slug': exerciseSlug,
      'substituted_for': substitutedFor,
      'set_number': setNumber,
      'weight_kg': weightKg,
      'reps': reps,
      'seconds': seconds,
      'rpe': rpe,
      'is_warmup': isWarmup,
      'completed': completed,
    };
  }

  factory SetRecord.fromJson(Map<String, dynamic> json) {
    return SetRecord(
      exerciseSlug: json['exercise_slug'] as String? ?? '',
      substitutedFor: json['substituted_for'] as String?,
      setNumber: (json['set_number'] as num?)?.toInt() ?? 1,
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      reps: (json['reps'] as num?)?.toInt(),
      seconds: (json['seconds'] as num?)?.toInt(),
      rpe: (json['rpe'] as num?)?.toInt(),
      isWarmup: json['is_warmup'] as bool? ?? false,
      completed: json['completed'] as bool? ?? true,
    );
  }
}

class WorkoutSessionRecord {
  const WorkoutSessionRecord({
    required this.id,
    this.programId,
    this.dayId,
    this.locationId,
    required this.locationName,
    required this.startedAt,
    this.completedAt,
    required this.durationSeconds,
    this.perceivedEffort,
    this.notes,
    required this.sets,
  });

  final String id;
  final String? programId;
  final String? dayId;
  final String? locationId;
  final String locationName;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int durationSeconds;
  final int? perceivedEffort;
  final String? notes;
  final List<SetRecord> sets;

  bool get isComplete => completedAt != null;

  int get completedSetCount => sets.where((set) => set.completed).length;

  int get totalReps => sets
      .where((set) => set.completed)
      .fold(0, (total, set) => total + (set.reps ?? 0));

  double get volumeKg => sets
      .where((set) => set.completed)
      .fold(0, (total, set) => total + set.volumeKg);

  Map<String, dynamic> toApiJson() {
    return {
      'client_id': id,
      'program_client_id': programId,
      'day_client_id': dayId,
      'location_client_id': locationId,
      'location_name': locationName,
      'started_at': startedAt.toUtc().toIso8601String(),
      'completed_at': completedAt?.toUtc().toIso8601String(),
      'duration_seconds': durationSeconds,
      'perceived_effort': perceivedEffort,
      'notes': notes,
      'sets': sets.map((set) => set.toApiJson()).toList(),
    };
  }

  factory WorkoutSessionRecord.fromJson(Map<String, dynamic> json) {
    return WorkoutSessionRecord(
      id: (json['client_id'] ?? json['id']) as String,
      programId: json['program_client_id'] as String?,
      dayId: json['day_client_id'] as String?,
      locationId: json['location_client_id'] as String?,
      locationName: json['location_name'] as String? ?? 'Training spot',
      startedAt:
          DateTime.tryParse(json['started_at'] as String? ?? '') ?? DateTime.now(),
      completedAt: DateTime.tryParse(json['completed_at'] as String? ?? ''),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      perceivedEffort: (json['perceived_effort'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      sets: (json['sets'] as List?)
              ?.whereType<Map>()
              .map((item) => SetRecord.fromJson(item.cast<String, dynamic>()))
              .toList(growable: false) ??
          const [],
    );
  }
}
