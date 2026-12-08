import 'package:uuid/uuid.dart';

import 'enums.dart';

class LocationProfile {
  const LocationProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.equipment,
    this.isActive = true,
  });

  final String id;
  final String name;
  final LocationType type;
  final List<String> equipment;
  final bool isActive;

  static const _uuid = Uuid();

  static List<LocationProfile> defaults() {
    return [
      LocationProfile(
        id: _uuid.v4(),
        name: 'Gym',
        type: LocationType.gym,
        equipment: _gymEquipment,
      ),
      LocationProfile(
        id: _uuid.v4(),
        name: 'Home',
        type: LocationType.home,
        equipment: _homeEquipment,
      ),
      LocationProfile(
        id: _uuid.v4(),
        name: 'Travel',
        type: LocationType.travel,
        equipment: _travelEquipment,
      ),
    ];
  }

  static const List<String> _gymEquipment = [
    'bodyweight',
    'dumbbells',
    'barbell',
    'kettlebell',
    'bench',
    'resistance_band',
    'pull_up_bar',
    'cable_machine',
    'machine',
    'trx',
    'treadmill',
    'rower',
    'bike',
    'jump_rope',
  ];

  static const List<String> _homeEquipment = [
    'bodyweight',
    'dumbbells',
    'bench',
    'resistance_band',
    'pull_up_bar',
    'kettlebell',
    'chair',
    'backpack',
  ];

  static const List<String> _travelEquipment = [
    'bodyweight',
    'resistance_band',
    'chair',
    'backpack',
  ];

  static List<String> presetEquipment(LocationType type) {
    switch (type) {
      case LocationType.gym:
        return List.of(_gymEquipment);
      case LocationType.home:
        return List.of(_homeEquipment);
      case LocationType.travel:
      case LocationType.hotel:
        return List.of(_travelEquipment);
      case LocationType.outdoor:
        return const ['bodyweight', 'resistance_band', 'pull_up_bar', 'bench'];
      case LocationType.office:
        return const ['bodyweight', 'resistance_band', 'chair'];
      case LocationType.other:
        return const ['bodyweight'];
    }
  }

  bool get canTrain => isActive && equipment.isNotEmpty;

  LocationProfile copyWith({
    String? name,
    LocationType? type,
    List<String>? equipment,
    bool? isActive,
  }) {
    return LocationProfile(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      equipment: equipment ?? this.equipment,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'client_id': id,
      'name': name,
      'type': type.apiValue,
      'equipment': equipment,
      'is_active': isActive,
    };
  }

  factory LocationProfile.fromJson(Map<String, dynamic> json) {
    final equipment = (json['equipment'] as List?)
            ?.whereType<String>()
            .toList(growable: false) ??
        const <String>[];
    final unique = <String>{'bodyweight', ...equipment}.toList();

    return LocationProfile(
      id: (json['client_id'] ?? json['id'] ?? _uuid.v4()) as String,
      name: json['name'] as String? ?? 'Training spot',
      type: LocationType.fromApi(json['type'] as String?),
      equipment: unique,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

String locationTypeLabel(LocationType type) => type.label;
