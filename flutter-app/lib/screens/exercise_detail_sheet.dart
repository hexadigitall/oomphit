import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../ui/widgets.dart';

Future<void> showExerciseDetail(
  BuildContext context,
  Exercise exercise,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.92,
      child: _ExerciseDetailSheet(exercise: exercise),
    ),
  );
}

class _ExerciseDetailSheet extends StatelessWidget {
  const _ExerciseDetailSheet({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PatternTile(pattern: exercise.pattern, size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(exercise.name, style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Pill(
                              label: exercise.pattern
                                  .replaceAll('_', ' ')
                                  .toUpperCase(),
                              tone: PillTone.primary,
                              dense: true,
                            ),
                            Pill(
                              label: exercise.level.label,
                              tone: PillTone.neutral,
                              dense: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (exercise.summary.isNotEmpty)
                Text(
                  exercise.summary,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 18),
              OomphCard(
                color: theme.colorScheme.surfaceContainerLow,
                borderColor: Colors.transparent,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: _Meta(
                        label: 'Equipment',
                        value: exercise.equipmentText,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 34,
                      color: theme.colorScheme.outlineVariant,
                    ),
                    Expanded(
                      child: _Meta(
                        label: 'Main muscles',
                        value: exercise.primaryMuscleText.isEmpty
                            ? 'Full body'
                            : exercise.primaryMuscleText,
                      ),
                    ),
                  ],
                ),
              ),
              if (exercise.steps.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text('How to do it', style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (var i = 0; i < exercise.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(top: 1),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            exercise.steps[i],
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (exercise.cues.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Cues that matter', style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final cue in exercise.cues)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 17,
                          color: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(cue, style: theme.textTheme.bodyMedium)),
                      ],
                    ),
                  ),
              ],
              if (exercise.mistakes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Watch for', style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final mistake in exercise.mistakes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.remove_circle_outline_rounded,
                          size: 17,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(mistake, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
              ],
              if (exercise.safetyNote.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.health_and_safety_outlined,
                        size: 20,
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          exercise.safetyNote,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onTertiaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: 9.5,
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
