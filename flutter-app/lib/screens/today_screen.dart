import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../models/enums.dart';
import '../models/program.dart';
import '../ui/widgets.dart';
import 'auth_screen.dart';
import 'locations_screen.dart';
import 'program_settings_screen.dart';
import 'workout_preview_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final theme = Theme.of(context);
    final profile = controller.profile;
    final program = controller.program;
    final activeLocation = controller.activeLocation;
    final now = DateTime.now();
    final greeting = _greeting(now);
    final displayName = profile?.displayName?.trim();
    final greetingLine = displayName == null || displayName.isEmpty
        ? '$greeting.'
        : '$greeting, ${controller.greetingName}.';
    final day = controller.nextDay;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await controller.refreshCatalog();
            if (controller.isAuthenticated) {
              await controller.syncNow();
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE, MMMM d')
                              .format(now)
                              .toUpperCase(),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          greetingLine,
                          style: theme.textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _LocationButton(
                    name: activeLocation?.name ?? 'Set up',
                    type: activeLocation?.type ?? LocationType.other,
                    onTap: () => _openLocations(context),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (controller.startupError != null)
                _InlineMessage(
                  icon: Icons.warning_amber_rounded,
                  message: controller.startupError!,
                ),
              if (profile == null || activeLocation == null || program == null)
                EmptyState(
                  icon: Icons.tune_rounded,
                  title: 'Finish setting up your plan',
                  message:
                      'Choose your goal, schedule, and first training location to unlock your adaptive plan.',
                  action: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProgramSettingsScreen(),
                      ),
                    ),
                    child: const Text('Set up my plan'),
                  ),
                )
              else if (day == null)
                _ProgramCompleteCard(controller: controller)
              else
                _TodayHero(
                  controller: controller,
                  day: day,
                  now: now,
                ),
              const SizedBox(height: 20),
              _WeekSnapshot(controller: controller),
              const SizedBox(height: 24),
              SectionHeading(
                title: 'This week',
                subtitle: program == null
                    ? null
                    : 'Week ${program.currentWeek} of ${program.totalWeeks}',
                action: program == null
                    ? null
                    : TextButton(
                        onPressed: () => _openSettings(context),
                        child: const Text('Adjust'),
                      ),
              ),
              const SizedBox(height: 10),
              if (program != null && day != null) ...[
                for (final plannedDay
                    in program.daysForWeek(program.currentWeek))
                  _DayRow(
                    controller: controller,
                    day: plannedDay,
                    isNext: plannedDay.id == day.id,
                  ),
              ],
              const SizedBox(height: 22),
              if (!controller.isAuthenticated) ...[
                _BackupCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AuthScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Training guidance is general information, not medical advice. Stop if you feel pain and seek qualified care.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _greeting(DateTime now) {
    if (now.hour < 12) {
      return 'Good morning';
    }
    if (now.hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  void _openLocations(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LocationsScreen()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProgramSettingsScreen()),
    );
  }
}

class _LocationButton extends StatelessWidget {
  const _LocationButton({
    required this.name,
    required this.type,
    required this.onTap,
  });

  final String name;
  final LocationType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconForLocation(type), size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 7),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 92),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.expand_more_rounded,
                size: 17,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({
    required this.controller,
    required this.day,
    required this.now,
  });

  final AppController controller;
  final ProgramDay day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<OomphColors>()!;
    final adapter = controller.sessionAdapter;
    final profile = controller.profile;
    final location = controller.activeLocation;
    final program = controller.program;
    final adapted = adapter != null && profile != null && location != null
        ? adapter.adapt(day: day, location: location, profile: profile)
        : null;
    final warnings = adapted?.warnings ?? const <String>[];
    final substitutions = adapted?.exercises
            .where((exercise) => exercise.isSubstituted)
            .length ??
        0;
    final minutes = adapted?.estimatedMinutes ?? day.estimatedMinutes;
    final setCount = day.totalSets;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors.heroGradient,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -48,
            top: -58,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.055),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Pill(
                      label: 'Up next',
                      icon: Icons.bolt_rounded,
                      tone: PillTone.neutral,
                      dense: true,
                    ),
                    const Spacer(),
                    Text(
                      'WEEK ${program?.currentWeek ?? 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.heroForeground.withValues(alpha: 0.6),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 44),
                Text(
                  day.focus,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: colors.heroForeground,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${day.label} · $minutes min · $setCount sets',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.heroForeground.withValues(alpha: 0.72),
                  ),
                ),
                if (substitutions > 0 || warnings.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_fix_high_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            substitutions > 0
                                ? '$substitutions movement${substitutions == 1 ? '' : 's'} adapted for ${location?.name}.'
                                : warnings.first,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.84),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => WorkoutPreviewScreen(day: day),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.heroForeground,
                    foregroundColor: const Color(0xFF2C130F),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start workout'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekSnapshot extends StatelessWidget {
  const _WeekSnapshot({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final progress = controller.progress;
    final program = controller.program;
    final done = program == null
        ? progress.thisWeek.sessions
        : program
            .daysForWeek(program.currentWeek)
            .where((day) => controller.completedDayIds.contains(day.id))
            .length;
    final target = program?.daysPerWeek ?? 3;
    return Row(
      children: [
        Expanded(
          child: StatTile(
            value: '$done/$target',
            label: 'Week',
            icon: Icons.check_circle_outline_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            value: '${progress.thisWeek.minutes}',
            label: 'Mins',
            icon: Icons.timer_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            value: '${progress.streakDays}',
            label: 'Streak',
            icon: Icons.local_fire_department_outlined,
          ),
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OomphCard(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        radius: 18,
        color: isNext && !done
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
            : null,
        borderColor: isNext && !done
            ? theme.colorScheme.primary.withValues(alpha: 0.55)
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
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: done
                    ? theme.colorScheme.secondaryContainer
                    : theme.colorScheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.play_arrow_rounded,
                size: 18,
                color: done
                    ? theme.colorScheme.onSecondaryContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.focus,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.label} · ${day.estimatedMinutes} min',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isNext && !done)
              const Pill(
                label: 'Next',
                tone: PillTone.primary,
                dense: true,
              )
            else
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

class _BackupCard extends StatelessWidget {
  const _BackupCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OomphCard(
      color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.42),
      borderColor: Colors.transparent,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.cloud_outlined,
              color: theme.colorScheme.onSecondary,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Back up your progress', style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  'Optional account. Your guest data stays on this device.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: theme.colorScheme.secondary,
          ),
        ],
      ),
    );
  }
}

class _ProgramCompleteCard extends StatelessWidget {
  const _ProgramCompleteCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OomphCard(
      color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
      borderColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            color: theme.colorScheme.onSecondaryContainer,
            size: 30,
          ),
          const SizedBox(height: 12),
          Text('Four weeks complete.', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'You finished this block. Start a fresh 4-week plan when you are ready, or take a lighter week.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              await controller.regenerateProgram();
              if (context.mounted) {
                showOomphSnack(context, 'A fresh 4-week plan is ready.');
              }
            },
            child: const Text('Start another block'),
          ),
        ],
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.onErrorContainer, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
