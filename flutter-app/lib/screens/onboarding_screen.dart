import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../models/enums.dart';
import '../models/location.dart';
import '../models/profile.dart';
import '../ui/widgets.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pageCount = 8;

  final _nameController = TextEditingController();
  late final List<LocationProfile> _locations = LocationProfile.defaults();

  int _step = 0;
  int _locationIndex = 0;
  Goal? _goal;
  Experience? _experience;
  int _days = 3;
  int _minutes = 30;
  final Set<String> _limitations = {};
  final Set<String> _equipment = {
    ...LocationProfile.presetEquipment(LocationType.gym),
  };
  UnitSystem _units = UnitSystem.kg;
  bool _saving = false;

  bool get _canContinue {
    switch (_step) {
      case 1:
        return _goal != null;
      case 2:
        return _experience != null;
      case 6:
        return _equipment.isNotEmpty;
      default:
        return true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _next() {
    if (!_canContinue) {
      return;
    }
    if (_step == 5) {
      _loadLocationEquipment(_locationIndex);
    }
    if (_step == 6) {
      _commitEquipment();
    }
    if (_step >= _pageCount - 1) {
      _finish();
      return;
    }
    setState(() => _step++);
  }

  void _back() {
    if (_step == 0) {
      return;
    }
    setState(() => _step--);
  }

  void _loadLocationEquipment(int index) {
    _locationIndex = index;
    _equipment
      ..clear()
      ..addAll(_locations[index].equipment);
  }

  void _commitEquipment() {
    final location = _locations[_locationIndex];
    _locations[_locationIndex] = location.copyWith(
      equipment: <String>{'bodyweight', ..._equipment}.toList(),
    );
  }

  Future<void> _finish() async {
    if (_saving) {
      return;
    }
    final goal = _goal;
    final experience = _experience;
    if (goal == null || experience == null) {
      return;
    }
    setState(() => _saving = true);
    _commitEquipment();
    final active = _locations[_locationIndex];
    final typedName = _nameController.text.trim();
    final existingName = context.read<AppController>().profile?.displayName?.trim();
    final displayName = typedName.isNotEmpty
        ? typedName
        : (existingName == null || existingName.isEmpty ? null : existingName);
    final profile = UserProfile(
      displayName: displayName,
      goal: goal,
      experience: experience,
      daysPerWeek: _days,
      sessionMinutes: _minutes,
      unitSystem: _units,
      limitations: _limitations.toList(),
      timezone: DateTime.now().timeZoneName,
    );
    try {
      await context.read<AppController>().completeOnboarding(
            profile: profile,
            locations: _locations,
            activeLocationId: active.id,
          );
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showOomphSnack(
          context,
          'We could not save your plan. Check your device storage and try again.',
          error: true,
        );
      }
    }
  }

  Future<void> _openAuth() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AuthScreen(initialMode: AuthMode.signIn),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      if (_step > 0)
                        IconButton(
                          onPressed: _back,
                          tooltip: 'Back',
                          icon: const Icon(Icons.arrow_back_rounded),
                        )
                      else
                        const SizedBox(width: 44),
                      const Spacer(),
                      const OomphLogo(showMark: false, size: 21),
                      const Spacer(),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${_step + 1}/$_pageCount',
                          textAlign: TextAlign.right,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / _pageCount,
                      minHeight: 5,
                      backgroundColor: theme.colorScheme.surfaceContainerHigh,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: SingleChildScrollView(
                  key: ValueKey(_step),
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                  child: _buildStep(context),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                16 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: _step == 0
                  ? Column(
                      children: [
                        FilledButton(
                          onPressed: _next,
                          child: const Text('Build my plan'),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _openAuth,
                          child: const Text('I already have an account'),
                        ),
                      ],
                    )
                  : FilledButton(
                      onPressed: _canContinue && !_saving ? _next : null,
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            )
                          : Text(
                              _step == _pageCount - 1
                                  ? 'Create my 4-week plan'
                                  : 'Continue',
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context) {
    switch (_step) {
      case 0:
        return _WelcomeStep(onSignIn: _openAuth);
      case 1:
        return _GoalStep(
          selected: _goal,
          onSelected: (goal) => setState(() => _goal = goal),
        );
      case 2:
        return _ExperienceStep(
          selected: _experience,
          onSelected: (experience) => setState(() => _experience = experience),
        );
      case 3:
        return _ScheduleStep(
          days: _days,
          minutes: _minutes,
          onDays: (days) => setState(() => _days = days),
          onMinutes: (minutes) => setState(() => _minutes = minutes),
        );
      case 4:
        return _LimitationsStep(
          selected: _limitations,
          onToggle: (value) {
            setState(() {
              if (!_limitations.add(value)) {
                _limitations.remove(value);
              }
            });
          },
          onClear: () => setState(_limitations.clear),
        );
      case 5:
        return _LocationStep(
          locations: _locations,
          selectedIndex: _locationIndex,
          onSelected: (index) => setState(() {
            _locationIndex = index;
            _loadLocationEquipment(index);
          }),
        );
      case 6:
        return _EquipmentStep(
          equipment: _equipment,
          locationName: _locations[_locationIndex].name,
          onToggle: (value) {
            setState(() {
              if (!_equipment.add(value)) {
                _equipment.remove(value);
              }
            });
          },
        );
      default:
        return _FinishStep(
          nameController: _nameController,
          units: _units,
          onUnits: (units) => setState(() => _units = units),
          goal: _goal ?? Goal.generalHealth,
          experience: _experience ?? Experience.beginner,
          days: _days,
          minutes: _minutes,
          location: _locations[_locationIndex],
          equipmentCount: _equipment.length,
        );
    }
  }
}

class _StepIntro extends StatelessWidget {
  const _StepIntro({
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final String eyebrow;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(title, style: theme.textTheme.displaySmall),
        const SizedBox(height: 10),
        Text(
          body,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 26),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected
              ? theme.colorScheme.primaryContainer.withValues(alpha: 0.55)
              : theme.colorScheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
              width: selected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      size: 22,
                      color: selected
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 3),
                        Text(
                          description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A2233), Color(0xFF7A1810)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Pill(
                label: 'Equipment-aware training',
                icon: Icons.auto_awesome_rounded,
                tone: PillTone.neutral,
                dense: true,
              ),
              const SizedBox(height: 52),
              const OomphLogo(size: 32),
              const SizedBox(height: 18),
              Text(
                'Your plan should\nnot fall apart\nwhen life moves.',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  height: 1.04,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Tell us how you train. We will build one honest 4-week plan that adapts when your equipment changes.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.76),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _WelcomeFeature(
                icon: Icons.place_rounded,
                title: 'Follows you',
                body: 'Gym, home, travel',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _WelcomeFeature(
                icon: Icons.offline_bolt_rounded,
                title: 'Works offline',
                body: 'Train without signal',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _WelcomeFeature(
                icon: Icons.timer_outlined,
                title: 'Honest time',
                body: '15–60 minutes',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            'No account needed to start. Your plan stays on this device.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(title, style: theme.textTheme.labelMedium),
          const SizedBox(height: 3),
          Text(
            body,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalStep extends StatelessWidget {
  const _GoalStep({required this.selected, required this.onSelected});

  final Goal? selected;
  final ValueChanged<Goal> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepIntro(
          eyebrow: 'Your focus',
          title: 'What should this\nplan do for you?',
          body: 'Pick the outcome that matters most. You can change this later without losing your history.',
        ),
        for (final goal in Goal.values)
          _ChoiceCard(
            icon: iconForGoal(goal),
            title: goal.label,
            description: goal.description,
            selected: selected == goal,
            onTap: () => onSelected(goal),
          ),
      ],
    );
  }
}

class _ExperienceStep extends StatelessWidget {
  const _ExperienceStep({required this.selected, required this.onSelected});

  final Experience? selected;
  final ValueChanged<Experience> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepIntro(
          eyebrow: 'Your starting point',
          title: 'How familiar is\ntraining right now?',
          body: 'No ranking. This sets the exercise choices and how quickly the plan progresses.',
        ),
        for (final experience in Experience.values)
          _ChoiceCard(
            icon: switch (experience) {
              Experience.beginner => Icons.spa_rounded,
              Experience.intermediate => Icons.trending_up_rounded,
              Experience.advanced => Icons.military_tech_rounded,
            },
            title: experience.label,
            description: experience.description,
            selected: selected == experience,
            onTap: () => onSelected(experience),
          ),
      ],
    );
  }
}

class _ScheduleStep extends StatelessWidget {
  const _ScheduleStep({
    required this.days,
    required this.minutes,
    required this.onDays,
    required this.onMinutes,
  });

  final int days;
  final int minutes;
  final ValueChanged<int> onDays;
  final ValueChanged<int> onMinutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepIntro(
          eyebrow: 'Your real week',
          title: 'Make the plan fit\nyour actual life.',
          body: 'Choose a schedule you can repeat. Consistency beats an ambitious plan you cannot keep.',
        ),
        Text('Days per week', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in [2, 3, 4, 5])
              ChoiceChip(
                label: Text('$value days'),
                selected: days == value,
                onSelected: (_) => onDays(value),
              ),
          ],
        ),
        const SizedBox(height: 26),
        Text('Session length', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        for (final value in [15, 20, 30, 45, 60])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ChoiceCard(
              icon: switch (value) {
                15 => Icons.bolt_rounded,
                20 => Icons.timer_outlined,
                30 => Icons.schedule_rounded,
                45 => Icons.hourglass_bottom_rounded,
                _ => Icons.all_inclusive_rounded,
              },
              title: '$value minutes',
              description: switch (value) {
                15 => 'A focused burst. Warm-up plus essentials.',
                20 => 'Short and complete. Great for busy days.',
                30 => 'The balanced default for steady progress.',
                45 => 'More main work, a finisher, and a cool-down.',
                _ => 'Full session with room to breathe between sets.',
              },
              selected: minutes == value,
              onTap: () => onMinutes(value),
            ),
          ),
      ],
    );
  }
}

class _LimitationsStep extends StatelessWidget {
  const _LimitationsStep({
    required this.selected,
    required this.onToggle,
    required this.onClear,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepIntro(
          eyebrow: 'Train around it',
          title: 'Anything we should\nwork around?',
          body: 'We will filter movements that commonly aggravate these areas. This is not medical advice—get a clinician’s guidance for pain or injury.',
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final limitation in Limitation.values)
              FilterChip(
                label: Text(limitation.label),
                selected: selected.contains(limitation.apiValue),
                onSelected: (_) => onToggle(limitation.apiValue),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (selected.isNotEmpty)
          TextButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded, size: 18),
            label: const Text('Clear all'),
          ),
        const SizedBox(height: 16),
        OomphCard(
          color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
          borderColor: Colors.transparent,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.health_and_safety_rounded,
                color: theme.colorScheme.onSecondaryContainer,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'You can always swap any exercise during a workout if something does not feel right.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationStep extends StatelessWidget {
  const _LocationStep({
    required this.locations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<LocationProfile> locations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepIntro(
          eyebrow: 'Your first space',
          title: 'Where are you\ntraining first?',
          body: 'We set up all three places now. Your plan will keep the same intent when you switch.',
        ),
        for (var i = 0; i < locations.length; i++)
          _ChoiceCard(
            icon: iconForLocation(locations[i].type),
            title: locations[i].name,
            description:
                '${locations[i].equipment.length} equipment options ready',
            selected: selectedIndex == i,
            onTap: () => onSelected(i),
          ),
        const SizedBox(height: 8),
        OomphCard(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderColor: Colors.transparent,
          child: Text(
            'You will confirm the exact equipment for ${locations[selectedIndex].name} next.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}

class _EquipmentStep extends StatelessWidget {
  const _EquipmentStep({
    required this.equipment,
    required this.locationName,
    required this.onToggle,
  });

  final Set<String> equipment;
  final String locationName;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepIntro(
          eyebrow: locationName,
          title: 'What do you\nactually have?',
          body: 'Be honest, not optimistic. We would rather give you a great bodyweight session than prescribe equipment you do not have.',
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in EquipmentType.values)
              if (item != EquipmentType.bodyweight)
                FilterChip(
                  label: Text(item.label),
                  selected: equipment.contains(item.apiValue),
                  onSelected: (_) => onToggle(item.apiValue),
                ),
          ],
        ),
        const SizedBox(height: 18),
        OomphCard(
          color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
          borderColor: Colors.transparent,
          child: Row(
            children: [
              Icon(
                Icons.accessibility_new_rounded,
                size: 20,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Bodyweight is always included. You can also add or edit equipment later.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FinishStep extends StatelessWidget {
  const _FinishStep({
    required this.nameController,
    required this.units,
    required this.onUnits,
    required this.goal,
    required this.experience,
    required this.days,
    required this.minutes,
    required this.location,
    required this.equipmentCount,
  });

  final TextEditingController nameController;
  final UnitSystem units;
  final ValueChanged<UnitSystem> onUnits;
  final Goal goal;
  final Experience experience;
  final int days;
  final int minutes;
  final LocationProfile location;
  final int equipmentCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepIntro(
          eyebrow: 'Ready to build',
          title: 'A few final\ndetails.',
          body: 'Your first 4-week plan is generated on this device and works offline. No account required.',
        ),
        TextField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'What should we call you? (optional)',
            hintText: 'First name',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 22),
        Text('Weight units', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        SegmentedButton<UnitSystem>(
          segments: const [
            ButtonSegment(
              value: UnitSystem.kg,
              label: Text('Kilograms'),
              icon: Icon(Icons.scale_rounded),
            ),
            ButtonSegment(
              value: UnitSystem.lb,
              label: Text('Pounds'),
              icon: Icon(Icons.fitness_center_rounded),
            ),
          ],
          selected: {units},
          onSelectionChanged: (selection) => onUnits(selection.first),
        ),
        const SizedBox(height: 22),
        OomphCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      iconForGoal(goal),
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(goal.label, style: theme.textTheme.titleMedium),
                        Text(
                          '${experience.label} · $days days/week · $minutes min',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 26),
              Row(
                children: [
                  Icon(
                    iconForLocation(location.type),
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${location.name} · $equipmentCount equipment options',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const Pill(label: '4 weeks', tone: PillTone.secondary, dense: true),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'You can adjust your goal, schedule, or equipment at any time. Your completed workouts stay in your history.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
