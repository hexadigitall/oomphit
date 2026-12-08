import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../models/program.dart';
import '../ui/widgets.dart';
import 'locations_screen.dart';
import 'program_settings_screen.dart';
import 'workout_preview_screen.dart';

class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key});

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
  int? _selectedWeek;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final theme = Theme.of(context);
    final program = controller.program;
    final profile = controller.profile;
    final week = program == null
        ? 1
        : (_selectedWeek ?? program.currentWeek).clamp(1, program.totalWeeks);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your plan'),
        actions: [
          IconButton(
            tooltip: 'Plan settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ProgramSettingsScreen(),
              ),
            ),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: program == null || profile == null
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: EmptyState(
                icon: Icons.calendar_today_rounded,
                title: 'No plan yet',
                message:
                    'Set your goal and schedule to generate a 4-week plan that adapts to your equipment.',
                action: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProgramSettingsScreen(),
                    ),
                  ),
                  child: const Text('Build my plan'),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                _PlanOverview(
                  controller: controller,
                  program: program,
                  week: week,
                ),
                const SizedBox(height: 22),
                SectionHeading(
                  title: 'Week $week',
                  subtitle: week == program.totalWeeks
                      ? 'Deload week. Move well and leave reps in reserve.'
                      : 'Three progressive weeks, then a lighter fourth week.',
                  action: TextButton(
                    onPressed: () => _showWeekPicker(context, controller, program),
                    child: const Text('Weeks'),
                  ),
                ),
                const SizedBox(height: 10),
                for (final day in program.daysForWeek(week))
                  _PlanDayCard(
                    controller: controller,
                    day: day,
                    isNext: controller.nextDay?.id == day.id,
                  ),
                const SizedBox(height: 18),
                OomphCard(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderColor: Colors.transparent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.alt_route_rounded,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'The plan follows you',
                            style: theme.textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'When you switch to another location, your next workout keeps the same movement intent and swaps only what your equipment cannot support.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LocationsScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.place_outlined, size: 18),
                        label: Text(
                          'Training at ${controller.activeLocation?.name ?? 'set a location'}',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _RebuildPlanButton(controller: controller),
              ],
            ),
    );
  }

  Future<void> _showWeekPicker(
    BuildContext context,
    AppController controller,
    ProgramPlan program,
  ) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choose a week', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'You can preview any week. Your current week only advances when you finish its sessions.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                for (var week = 1; week <= program.totalWeeks; week++)
                  ListTile(
                    leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: week == program.currentWeek
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surfaceContainerHigh,
                      child: Text(
                        '$week',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    title: Text(week == program.totalWeeks ? 'Week $week · Deload' : 'Week $week'),
                    subtitle: Text(
                      '${program.daysForWeek(week).length} sessions · '
                      '${program.daysForWeek(week).where((day) => controller.completedDayIds.contains(day.id)).length} complete',
                    ),
                    trailing: week == program.currentWeek
                        ? const Pill(label: 'Current', tone: PillTone.primary, dense: true)
                        : null,
                    onTap: () => Navigator.of(context).pop(week),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null && mounted) {
      setState(() => _selectedWeek = selected);
    }
  }
}

class _PlanOverview extends StatelessWidget {
  const _PlanOverview({
    required this.controller,
    required this.program,
    required this.week,
  });

  final AppController controller;
  final ProgramPlan program;
  final int week;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<OomphColors>()!;
    final completed = program.completedCount(controller.completedDayIds);
    final total = program.days.length;
    final weekDays = program.daysForWeek(week);
    final weekDone = weekDays
        .where((day) => controller.completedDayIds.contains(day.id))
        .length;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.heroGradient,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Pill(
                label: program.goal.label,
                icon: iconForGoal(program.goal),
                tone: PillTone.neutral,
                dense: true,
              ),
              const Spacer(),
              Text(
                'WEEK $week OF ${program.totalWeeks}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.65),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),
          Text(
            '${program.daysPerWeek} days a week.\n${program.sessionMinutes} minutes at a time.',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.heroForeground,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : completed / total,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.14),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF8EE7C0)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '$completed of $total sessions complete',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
              const Spacer(),
              Text(
                'Week $week: $weekDone/${weekDays.length}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanDayCard extends StatelessWidget {
  const _PlanDayCard({
    required this.controller,
    required this.day,
    required this.isNext,
  });

  final AppController controller;
  final ProgramDay day;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = controller.completedDayIds.contains(day.id);
    final patterns = day.exercises
        .map((exercise) => controller.catalog?.bySlug(exercise.exerciseSlug)?.pattern)
        .whereType<String>()
        .toSet()
        .take(3)
        .toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OomphCard(
        padding: const EdgeInsets.all(15),
        radius: 22,
        color: isNext && !done
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.28)
            : null,
        borderColor: isNext && !done
            ? theme.colorScheme.primary.withValues(alpha: 0.5)
            : null,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => WorkoutPreviewScreen(day: day),
            ),
          );
        },
        child: Row(
          children: [
            Column(
              children: [
                for (final pattern in patterns)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: PatternTile(pattern: pattern, size: 34),
                  ),
              ],
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(day.focus, style: theme.textTheme.titleMedium),
                      ),
                      if (done)
                        const Pill(
                          label: 'Done',
                          icon: Icons.check_rounded,
                          tone: PillTone.success,
                          dense: true,
                        )
                      else if (isNext)
                        const Pill(
                          label: 'Next',
                          tone: PillTone.primary,
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${day.label} · ${day.estimatedMinutes} min · ${day.totalSets} sets',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    day.exercises
                        .where((exercise) => exercise.block == 'main')
                        .map((exercise) =>
                            controller.catalog?.bySlug(exercise.exerciseSlug)?.name ??
                            exercise.exerciseSlug)
                        .take(2)
                        .join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _RebuildPlanButton extends StatelessWidget {
  const _RebuildPlanButton({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton.icon(
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Rebuild this plan?'),
            content: const Text(
              'This creates a new 4-week block from your current goal, schedule, and equipment. Your workout history stays intact.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Keep plan'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Rebuild'),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) {
          return;
        }
        await controller.regenerateProgram();
        if (context.mounted) {
          showOomphSnack(context, 'A fresh 4-week plan is ready.');
        }
      },
      icon: Icon(Icons.auto_awesome_rounded, size: 18, color: theme.colorScheme.primary),
      label: const Text('Rebuild from current setup'),
    );
  }
}
