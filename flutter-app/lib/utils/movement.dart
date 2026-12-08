String patternLabel(String pattern) {
  switch (pattern) {
    case 'squat':
      return 'squat';
    case 'hinge':
      return 'hip hinge';
    case 'lunge':
      return 'lunge';
    case 'horizontal_push':
      return 'horizontal push';
    case 'vertical_push':
      return 'overhead push';
    case 'horizontal_pull':
      return 'horizontal pull';
    case 'vertical_pull':
      return 'vertical pull';
    case 'core':
      return 'core';
    case 'carry':
      return 'loaded carry';
    case 'cardio':
      return 'cardio';
    case 'mobility':
      return 'mobility';
    default:
      return pattern.replaceAll('_', ' ');
  }
}

String familyLabel(String family) {
  switch (family) {
    case 'squat':
      return 'squat';
    case 'hinge':
      return 'hinge';
    case 'lunge':
      return 'lunge';
    case 'horizontal_push':
      return 'push';
    case 'vertical_push':
      return 'overhead press';
    case 'horizontal_pull':
      return 'row';
    case 'vertical_pull':
      return 'pull';
    case 'core_anti_extension':
      return 'anti-extension core';
    case 'core_anti_lateral':
      return 'lateral core';
    case 'core_anti_rotation':
      return 'anti-rotation core';
    case 'core_flexion':
      return 'core flexion';
    case 'core_rotation':
      return 'rotation';
    case 'carry':
      return 'carry';
    case 'cardio':
      return 'cardio';
    case 'mobility':
      return 'mobility';
    default:
      return family.replaceAll('_', ' ');
  }
}

String blockLabel(String block) {
  switch (block) {
    case 'warmup':
      return 'Warm-up';
    case 'main':
      return 'Main work';
    case 'finisher':
      return 'Finisher';
    case 'cooldown':
      return 'Cool-down';
    default:
      return block;
  }
}

int stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}
