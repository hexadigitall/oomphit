enum Goal {
  strength('strength', 'Strength', 'Lift heavier with confident, simple progressions.'),
  muscle('muscle', 'Build muscle', 'Add size with balanced volume and honest recovery.'),
  fatLoss('fat_loss', 'Lose fat', 'Keep your muscle while burning more energy.'),
  generalHealth('general_health', 'Feel healthier', 'Move well, get stronger, and build a habit.'),
  mobility('mobility', 'Move better', 'Unlock stiff hips, shoulders, and spine.');

  const Goal(this.apiValue, this.label, this.description);

  final String apiValue;
  final String label;
  final String description;

  static Goal fromApi(String? value) {
    return Goal.values.firstWhere(
      (goal) => goal.apiValue == value,
      orElse: () => Goal.generalHealth,
    );
  }
}

enum Experience {
  beginner('beginner', 'New or returning', 'New to training or back after a break.'),
  intermediate('intermediate', 'Intermediate', 'Training consistently for 6+ months.'),
  advanced('advanced', 'Advanced', 'Years of structured training and solid technique.');

  const Experience(this.apiValue, this.label, this.description);

  final String apiValue;
  final String label;
  final String description;

  int get rank => index;

  static Experience fromApi(String? value) {
    return Experience.values.firstWhere(
      (experience) => experience.apiValue == value,
      orElse: () => Experience.beginner,
    );
  }
}

enum Level {
  beginner('beginner', 'Beginner'),
  intermediate('intermediate', 'Intermediate'),
  advanced('advanced', 'Advanced');

  const Level(this.apiValue, this.label);

  final String apiValue;
  final String label;

  int get rank => index;

  static Level fromApi(String? value) {
    return Level.values.firstWhere(
      (level) => level.apiValue == value,
      orElse: () => Level.beginner,
    );
  }
}

enum Impact {
  low('low', 'Low impact'),
  moderate('moderate', 'Moderate impact'),
  high('high', 'High impact');

  const Impact(this.apiValue, this.label);

  final String apiValue;
  final String label;

  int get rank => index;

  static Impact fromApi(String? value) {
    return Impact.values.firstWhere(
      (impact) => impact.apiValue == value,
      orElse: () => Impact.low,
    );
  }
}

enum LocationType {
  gym('gym', 'Gym'),
  home('home', 'Home'),
  travel('travel', 'Travel'),
  hotel('hotel', 'Hotel'),
  outdoor('outdoor', 'Outdoors'),
  office('office', 'Office'),
  other('other', 'Other');

  const LocationType(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static LocationType fromApi(String? value) {
    return LocationType.values.firstWhere(
      (type) => type.apiValue == value,
      orElse: () => LocationType.other,
    );
  }
}

enum EquipmentType {
  bodyweight('bodyweight', 'Bodyweight'),
  dumbbells('dumbbells', 'Dumbbells'),
  barbell('barbell', 'Barbell'),
  kettlebell('kettlebell', 'Kettlebell'),
  bench('bench', 'Bench'),
  resistanceBand('resistance_band', 'Resistance band'),
  pullUpBar('pull_up_bar', 'Pull-up bar'),
  cableMachine('cable_machine', 'Cable machine'),
  machine('machine', 'Gym machine'),
  trx('trx', 'TRX'),
  chair('chair', 'Sturdy chair'),
  backpack('backpack', 'Backpack'),
  treadmill('treadmill', 'Treadmill'),
  rower('rower', 'Rowing machine'),
  bike('bike', 'Stationary bike'),
  jumpRope('jump_rope', 'Jump rope');

  const EquipmentType(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static EquipmentType? fromApi(String? value) {
    for (final equipment in EquipmentType.values) {
      if (equipment.apiValue == value) {
        return equipment;
      }
    }
    return null;
  }
}

enum UnitSystem {
  kg('kg', 'Kilograms', 'kg'),
  lb('lb', 'Pounds', 'lb');

  const UnitSystem(this.apiValue, this.label, this.shortLabel);

  final String apiValue;
  final String label;
  final String shortLabel;

  static UnitSystem fromApi(String? value) {
    return UnitSystem.values.firstWhere(
      (unit) => unit.apiValue == value,
      orElse: () => UnitSystem.kg,
    );
  }
}

enum Limitation {
  knees('knees', 'Knees'),
  lowerBack('lower_back', 'Lower back'),
  shoulders('shoulders', 'Shoulders'),
  wrists('wrists', 'Wrists'),
  ankles('ankles', 'Ankles'),
  hips('hips', 'Hips'),
  neck('neck', 'Neck');

  const Limitation(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static Limitation? fromApi(String? value) {
    for (final limitation in Limitation.values) {
      if (limitation.apiValue == value) {
        return limitation;
      }
    }
    return null;
  }
}

String limitationLabel(String apiValue) {
  return Limitation.fromApi(apiValue)?.label ?? apiValue;
}

String equipmentLabel(String apiValue) {
  return EquipmentType.fromApi(apiValue)?.label ?? apiValue;
}
