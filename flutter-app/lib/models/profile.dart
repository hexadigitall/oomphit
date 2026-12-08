import 'enums.dart';

class UserProfile {
  const UserProfile({
    this.displayName,
    required this.goal,
    required this.experience,
    required this.daysPerWeek,
    required this.sessionMinutes,
    required this.unitSystem,
    required this.limitations,
    required this.timezone,
    this.onboardingCompletedAt,
  });

  final String? displayName;
  final Goal goal;
  final Experience experience;
  final int daysPerWeek;
  final int sessionMinutes;
  final UnitSystem unitSystem;
  final List<String> limitations;
  final String timezone;
  final DateTime? onboardingCompletedAt;

  bool get isOnboarded => onboardingCompletedAt != null;

  factory UserProfile.defaults() {
    return UserProfile(
      goal: Goal.generalHealth,
      experience: Experience.beginner,
      daysPerWeek: 3,
      sessionMinutes: 30,
      unitSystem: UnitSystem.kg,
      limitations: const [],
      timezone: DateTime.now().timeZoneName,
    );
  }

  UserProfile copyWith({
    String? displayName,
    Goal? goal,
    Experience? experience,
    int? daysPerWeek,
    int? sessionMinutes,
    UnitSystem? unitSystem,
    List<String>? limitations,
    String? timezone,
    DateTime? onboardingCompletedAt,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      goal: goal ?? this.goal,
      experience: experience ?? this.experience,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      sessionMinutes: sessionMinutes ?? this.sessionMinutes,
      unitSystem: unitSystem ?? this.unitSystem,
      limitations: limitations ?? this.limitations,
      timezone: timezone ?? this.timezone,
      onboardingCompletedAt:
          onboardingCompletedAt ?? this.onboardingCompletedAt,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'display_name': displayName,
      'goal': goal.apiValue,
      'experience': experience.apiValue,
      'days_per_week': daysPerWeek,
      'session_minutes': sessionMinutes,
      'unit_system': unitSystem.apiValue,
      'limitations': limitations,
      'onboarding_completed_at': onboardingCompletedAt?.toUtc().toIso8601String(),
      'timezone': timezone,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      displayName: json['display_name'] as String?,
      goal: Goal.fromApi(json['goal'] as String?),
      experience: Experience.fromApi(json['experience'] as String?),
      daysPerWeek: (json['days_per_week'] as num?)?.toInt() ?? 3,
      sessionMinutes: (json['session_minutes'] as num?)?.toInt() ?? 30,
      unitSystem: UnitSystem.fromApi(json['unit_system'] as String?),
      limitations: (json['limitations'] as List?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      timezone: json['timezone'] as String? ?? 'UTC',
      onboardingCompletedAt:
          DateTime.tryParse(json['onboarding_completed_at'] as String? ?? ''),
    );
  }
}
