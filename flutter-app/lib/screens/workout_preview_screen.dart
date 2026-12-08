import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../engines/session_adapter.dart';
import '../models/program.dart';
import '../ui/widgets.dart';
import '../utils/movement.dart';
import 'exercise_detail_sheet.dart';
import 'workout_session_screen.dart';

class WorkoutPreviewScreen extends StatelessWidget {
  const WorkoutPreviewScreen({super.key, required this.day});

  final ProgramDay day;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final theme = Theme.of(context);
    final profile = controller.profile;
    final location = controller.activeLocation;
    final adapter = controller.sessionAdapter;
    final program = controller.program;

    if (profile == null || location == null || adapter == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Session')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: EmptyState(
            icon: Icons.tune_rounded,
            title: 'Your setup is incomplete',
            message: 'Add a training location before opening this session.',
          ),
        ),
      );
    }

    final adapted = adapter.adapt(
      day: day,
      location: location,
      profile: profile,
    );
    final completed = controller.completedDayIds.contains(day.id);
    final colors = theme.extension<OomphColors>()!;
    final blocks = _groupedBlocks(adapted.exercises);
    final substitutionCount = adapted.exercises
        .where((exercise) => exercise.isSubstituted)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text('${day.label} · Week ${day.weekNumber}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Pill(
                label: location.name,
                icon: iconForLocation(location.type),
                tone: PillTone.neutral,
                dense: true,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (adapted.hasAdaptations)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '$substitutionCount ${substitutionCount == 1 ? 'movement' : 'movements'} adapted for ${location.name}.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            FilledButton.icon(
              onPressed: adapted.exercises.isEmpty
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => WorkoutSessionScreen(
                            day: day,
                            adapted: adapted,
                          ),
                        ),
                      );
                    },
              icon: Icon(completed ? Icons.replay_rounded : Icons.play_arrow_rounded),
              label: Text(completed ? 'Train this session again' : 'Start workout'),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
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
                      label: completed ? 'Completed' : day.focus,
                      icon: completed ? Icons.check_rounded : Icons.bolt_rounded,
                      tone: PillTone.neutral,
                      dense: true,
                    ),
                    const Spacer(),
                    Text(
                      '${adapted.estimatedMinutes} MIN · ${adapted.exercises.length} MOVES',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.64),
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                Text(
                  day.focus,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: colors.heroForeground,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${day.totalSets} planned sets · ${program?.goal.label ?? 'General health'} · ${location.name}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          if (adapted.warnings.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final warning in adapted.warnings)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.auto_fix_high_rounded,
                      size: 18,
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        warning,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 18),
          for (final block in blocks.entries) ...[
            Text(
              blockLabel(block.key).toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            OomphCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  for (final item in block.value)
                    _PreviewExerciseRow(
                      adapted: item,
                      onTap: () => showExerciseDetail(context, item.exercise),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            'You can swap any movement during the workout. Stop if something causes sharp pain.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<AdaptedExercise>> _groupedBlocks(
    List<AdaptedExercise> exercises,
  ) {
    final grouped = <String, List<AdaptedExercise>>{};
    for (final item in exercises) {
      grouped.putIfAbsent(item.planned.block, () => []).add(item);
    }
    return grouped;
  }
}

class _PreviewExerciseRow extends StatelessWidget {
  const _PreviewExerciseRow({required this.adapted, required this.onTap});

  final AdaptedExercise adapted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final planned = adapted.planned;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            PatternTile(pattern: adapted.exercise.pattern, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          adapted.exercise.name,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (adapted.isSubstituted)
                        const Pill(
                          label: 'Swapped',
                          tone: PillTone.tertiary,
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    prescriptionText(
                      exercise: adapted.exercise,
                      repMin: planned.repMin,
                      repMax: planned.repMax,
                      sets: planned.sets,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (adapted.isSubstituted) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Instead of ${adapted.original.name}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.tertiary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
