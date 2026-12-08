import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../ui/widgets.dart';
import 'locations_screen.dart';

class ProgramSettingsScreen extends StatefulWidget {
  const ProgramSettingsScreen({super.key});

  @override
  State<ProgramSettingsScreen> createState() => _ProgramSettingsScreenState();
}

class _ProgramSettingsScreenState extends State<ProgramSettingsScreen> {
  late Goal _goal;
  late Experience _experience;
  late int _days;
  late int _minutes;
  late UnitSystem _units;
  late final Set<String> _limitations;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AppController>().profile ?? UserProfile.defaults();
    _goal = profile.goal;
    _experience = profile.experience;
    _days = profile.daysPerWeek;
    _minutes = profile.sessionMinutes;
    _units = profile.unitSystem;
    _limitations = {...profile.limitations};
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    final controller = context.read<AppController>();
    final base = controller.profile ?? UserProfile.defaults();
    final updated = base.copyWith(
      goal: _goal,
      experience: _experience,
      daysPerWeek: _days,
      sessionMinutes: _minutes,
      unitSystem: _units,
      limitations: _limitations.toList(growable: false),
    );
    await controller.updateProfile(updated, regenerate: true);
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Plan rebuilt. Your workout history was kept.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<AppController>();
    final location = controller.activeLocation;

    return Scaffold(
      appBar: AppBar(title: const Text('Plan preferences')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                )
              : const Text('Save and rebuild plan'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 20,
                  color: theme.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Saving rebuilds your 4-week plan from this setup. Completed sessions and personal bests stay in your history.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onTertiaryContainer,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Goal'),
          for (final goal in Goal.values)
            _OptionCard(
              icon: iconForGoal(goal),
              title: goal.label,
              subtitle: goal.description,
              selected: _goal == goal,
              onTap: () => setState(() => _goal = goal),
            ),
          const SizedBox(height: 18),
          const _SectionLabel('Experience'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final experience in Experience.values)
                ChoiceChip(
                  label: Text(experience.label),
                  selected: _experience == experience,
                  onSelected: (_) => setState(() => _experience = experience),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Days per week'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final days in [2, 3, 4, 5])
                ChoiceChip(
                  label: Text('$days days'),
                  selected: _days == days,
                  onSelected: (_) => setState(() => _days = days),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Session length'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in [15, 20, 30, 45, 60])
                ChoiceChip(
                  label: Text('$minutes min'),
                  selected: _minutes == minutes,
                  onSelected: (_) => setState(() => _minutes = minutes),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Weight units'),
          SegmentedButton<UnitSystem>(
            segments: const [
              ButtonSegment(value: UnitSystem.kg, label: Text('Kilograms')),
              ButtonSegment(value: UnitSystem.lb, label: Text('Pounds')),
            ],
            selected: {_units},
            onSelectionChanged: (value) =>
                setState(() => _units = value.first),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Work around'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final limitation in Limitation.values)
                FilterChip(
                  label: Text(limitation.label),
                  selected: _limitations.contains(limitation.apiValue),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _limitations.add(limitation.apiValue);
                      } else {
                        _limitations.remove(limitation.apiValue);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'These filters are a training preference, not a diagnosis. Seek a clinician for pain or injury.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Active location'),
          OomphCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LocationsScreen()),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    iconForLocation(location?.type ?? LocationType.other),
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location?.name ?? 'No location set',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        location == null
                            ? 'Add a place to train'
                            : '${location.equipment.length} equipment options',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your plan is generated offline on this device. Budget about 15 seconds for a rebuild.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 1.1,
              fontSize: 10.5,
            ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
            : theme.colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 21,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
