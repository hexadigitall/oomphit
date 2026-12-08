import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../models/enums.dart';
import '../models/progress.dart';
import '../models/session.dart';
import '../ui/widgets.dart';
import 'workout_preview_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final theme = Theme.of(context);
    final summary = controller.progress;
    final units = controller.profile?.unitSystem ?? UnitSystem.kg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          IconButton(
            tooltip: 'Sync now',
            onPressed: controller.isAuthenticated && !controller.isSyncing
                ? () async {
                    final synced = await controller.syncNow();
                    if (context.mounted) {
                      showOomphSnack(
                        context,
                        synced
                            ? 'Progress synced.'
                            : 'Offline. Your local progress is safe.',
                        error: !synced,
                      );
                    }
                  }
                : null,
            icon: controller.isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    controller.isAuthenticated
                        ? Icons.sync_rounded
                        : Icons.cloud_off_rounded,
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: !summary.hasData
          ? ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              children: [
                EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Your first finish line is close',
                  message:
                      'Complete a session and this space fills with real sets, minutes, and personal bests. We only show what you actually did.',
                  action: controller.nextDay == null
                      ? null
                      : FilledButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WorkoutPreviewScreen(
                                day: controller.nextDay!,
                              ),
                            ),
                          ),
                          child: const Text('Open next session'),
                        ),
                ),
                const SizedBox(height: 16),
                OomphCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('What we track', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      const _TrackRow(
                        icon: Icons.check_circle_outline_rounded,
                        text: 'Completed sets and honest working weight',
                      ),
                      const _TrackRow(
                        icon: Icons.timer_outlined,
                        text: 'Session minutes and weekly consistency',
                      ),
                      const _TrackRow(
                        icon: Icons.trending_up_rounded,
                        text: 'Personal bests from your logged sets',
                      ),
                      const _TrackRow(
                        icon: Icons.place_outlined,
                        text: 'The location where each session happened',
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                _ProgressHero(summary: summary),
                const SizedBox(height: 18),
                _WeekChart(summary: summary),
                const SizedBox(height: 22),
                SectionHeading(
                  title: 'All time',
                  subtitle: 'Since you started on this device',
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.65,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    StatTile(
                      value: '${summary.totals.sessions}',
                      label: 'Sessions',
                      icon: Icons.calendar_month_outlined,
                    ),
                    StatTile(
                      value: '${summary.totals.completedSets}',
                      label: 'Working sets',
                      icon: Icons.checklist_rounded,
                    ),
                    StatTile(
                      value: _formatVolume(summary.totals.volumeKg, units),
                      label: 'Volume',
                      icon: Icons.fitness_center_rounded,
                    ),
                    StatTile(
                      value: formatMinutes(summary.totals.minutes),
                      label: 'Time trained',
                      icon: Icons.timer_outlined,
                    ),
                  ],
                ),
                if (summary.recentPrs.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const SectionHeading(
                    title: 'Recent personal bests',
                    subtitle: 'Heaviest logged set in the last 30 days',
                  ),
                  const SizedBox(height: 10),
                  OomphCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(
                      children: [
                        for (final pr in summary.recentPrs)
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 2,
                            ),
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.tertiaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.emoji_events_outlined,
                                color: theme.colorScheme.onTertiaryContainer,
                                size: 20,
                              ),
                            ),
                            title: Text(pr.name),
                            subtitle: Text(
                              '${pr.reps} reps · ${DateFormat('MMM d').format(pr.achievedAt)}',
                            ),
                            trailing: Text(
                              formatWeight(pr.value, units),
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (summary.topExercises.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const SectionHeading(
                    title: 'Most trained',
                    subtitle: 'By working volume',
                  ),
                  const SizedBox(height: 10),
                  OomphCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Column(
                      children: [
                        for (var i = 0; i < summary.topExercises.length; i++)
                          _TopExerciseRow(
                            rank: i + 1,
                            entry: summary.topExercises[i],
                            units: units,
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                const SectionHeading(
                  title: 'Recent sessions',
                  subtitle: 'Your training log stays on this device',
                ),
                const SizedBox(height: 10),
                if (controller.sessions.isEmpty)
                  Text(
                    'No sessions yet.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  for (final session in controller.sessions.take(6))
                    _SessionRow(session: session, controller: controller),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'PRs use the heaviest weight you log, not estimated 1RM. Keep form first.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
    );
  }

  static String _formatVolume(double kg, UnitSystem units) {
    final value = units == UnitSystem.lb ? kg * 2.2046226218 : kg;
    return '${NumberFormat.compact(locale: 'en').format(value)} ${units.shortLabel}';
  }
}

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<OomphColors>()!;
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONSISTENCY, NOT NOISE',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.62),
                    letterSpacing: 1.2,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '${summary.totals.sessions}',
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: colors.heroForeground,
                    fontSize: 54,
                  ),
                ),
                Text(
                  summary.totals.sessions == 1
                      ? 'session finished'
                      : 'sessions finished',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 8,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: const Color(0xFFF5C26B),
                  size: 24,
                ),
                Text(
                  '${summary.streakDays}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colors.heroForeground,
                    fontSize: 26,
                  ),
                ),
                Text(
                  'day streak',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.62),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final peak = summary.weekly.fold<int>(
      1,
      (best, week) => week.sessions > best ? week.sessions : best,
    );
    return OomphCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Sessions per week', style: theme.textTheme.titleMedium),
              const Spacer(),
              Pill(
                label: '${summary.thisWeek.sessions} this week',
                tone: PillTone.secondary,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 105,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < summary.weekly.length; i++)
                  Expanded(
                    child: Semantics(
                      label:
                          'Week of ${DateFormat('MMM d').format(summary.weekly[i].weekStart)}: ${summary.weekly[i].sessions} ${summary.weekly[i].sessions == 1 ? 'session' : 'sessions'}',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${summary.weekly[i].sessions}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontSize: 9.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              height: summary.weekly[i].sessions == 0
                                  ? 3
                                  : 8 +
                                      (52 *
                                          summary.weekly[i].sessions /
                                          peak),
                              decoration: BoxDecoration(
                                color: i == summary.weekly.length - 1
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.primary
                                        .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              i == summary.weekly.length - 1
                                  ? 'Now'
                                  : DateFormat('M/d').format(
                                      summary.weekly[i].weekStart,
                                    ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 8.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${summary.thisWeek.sessions} ${summary.thisWeek.sessions == 1 ? 'session' : 'sessions'} and ${summary.thisWeek.minutes} ${summary.thisWeek.minutes == 1 ? 'minute' : 'minutes'} this week. Keep the next one honest.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopExerciseRow extends StatelessWidget {
  const _TopExerciseRow({
    required this.rank,
    required this.entry,
    required this.units,
  });

  final int rank;
  final ExerciseProgress entry;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$rank',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name, style: theme.textTheme.bodyMedium),
                Text(
                  '${entry.sets} working ${entry.sets == 1 ? 'set' : 'sets'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            entry.volumeKg > 0
                ? ProgressScreen._formatVolume(entry.volumeKg, units)
                : units == UnitSystem.lb
                    ? '${(entry.bestWeightKg * 2.2046226218).toStringAsFixed(0)} lb'
                    : '${entry.bestWeightKg.toStringAsFixed(0)} kg',
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.controller});

  final WorkoutSessionRecord session;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = controller.program?.days
        .where((day) => day.id == session.dayId)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OomphCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        radius: 16,
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 19,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day?.focus ?? 'Workout',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormat('MMM d, h:mm a').format(session.startedAt.toLocal())} · ${session.locationName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${session.completedSetCount} ${session.completedSetCount == 1 ? 'set' : 'sets'} · ${formatMinutes((session.durationSeconds / 60).round().clamp(1, 999))}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.secondary),
          const SizedBox(width: 9),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
