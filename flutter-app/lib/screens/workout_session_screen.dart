import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../engines/session_adapter.dart';
import '../engines/substitution_engine.dart';
import '../models/enums.dart';
import '../models/exercise.dart';
import '../models/program.dart';
import '../models/session.dart';
import '../ui/widgets.dart';
import '../utils/movement.dart';
import 'exercise_detail_sheet.dart';

class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({
    super.key,
    required this.day,
    required this.adapted,
  });

  final ProgramDay day;
  final AdaptedDay adapted;

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  final _uuid = const Uuid();
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();

  late final List<AdaptedExercise> _exercises = [...widget.adapted.exercises];
  final Map<int, List<SetRecord>> _setsByPosition = {};

  late final DateTime _startedAt;
  int _index = 0;
  Timer? _restTimer;
  int _restRemaining = 0;
  int _restTotal = 0;
  bool _saving = false;

  AdaptedExercise get _current => _exercises[_index];

  List<SetRecord> get _currentSets =>
      _setsByPosition[_current.planned.position] ?? const [];

  bool get _isLast => _index == _exercises.length - 1;

  int get _totalLoggedSets =>
      _setsByPosition.values.fold<int>(0, (total, sets) => total + sets.length);

  double get _totalVolumeKg => _setsByPosition.values
      .expand((sets) => sets)
      .fold<double>(0, (total, set) => total + set.volumeKg);

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _prepareCurrent();
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _prepareCurrent() {
    final planned = _current.planned;
    final suggested = _suggestedWeight(_current.exercise.slug);
    _weightController.text = suggested;
    _repsController.text =
        _current.exercise.isTimed ? '${planned.repMax}' : '${planned.repMax}';
  }

  String _suggestedWeight(String slug) {
    final units = context.read<AppController>().profile?.unitSystem ?? UnitSystem.kg;
    final sessions = context.read<AppController>().sessions;
    for (final session in sessions) {
      for (final set in session.sets) {
        if (set.exerciseSlug == slug && set.weightKg != null && set.weightKg! > 0) {
          final value = units == UnitSystem.lb
              ? set.weightKg! * 2.2046226218
              : set.weightKg!;
          return value % 1 == 0
              ? value.toStringAsFixed(0)
              : value.toStringAsFixed(1);
        }
      }
    }
    return '';
  }

  void _startRest(int seconds) {
    if (seconds <= 0) {
      return;
    }
    _restTimer?.cancel();
    setState(() {
      _restTotal = seconds;
      _restRemaining = seconds;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_restRemaining <= 1) {
        timer.cancel();
        setState(() => _restRemaining = 0);
        return;
      }
      setState(() => _restRemaining--);
    });
  }

  void _addRest() {
    if (_restRemaining == 0) {
      _startRest(30);
      return;
    }
    setState(() {
      _restRemaining += 15;
      _restTotal += 15;
    });
  }

  void _skipRest() {
    _restTimer?.cancel();
    setState(() => _restRemaining = 0);
  }

  void _logSet() {
    if (_saving) {
      return;
    }
    final planned = _current.planned;
    final timed = _current.exercise.isTimed;
    final units = context.read<AppController>().profile?.unitSystem ?? UnitSystem.kg;
    final value = int.tryParse(_repsController.text.trim());
    if (value == null || value <= 0) {
      showOomphSnack(
        context,
        timed ? 'Enter the seconds you held.' : 'Enter the reps you completed.',
        error: true,
      );
      return;
    }

    final weightText = _weightController.text.trim();
    final parsedWeight = weightText.isEmpty ? null : double.tryParse(weightText);
    if (weightText.isNotEmpty && (parsedWeight == null || parsedWeight < 0)) {
      showOomphSnack(context, 'Enter a valid weight.', error: true);
      return;
    }

    final set = SetRecord(
      exerciseSlug: _current.exercise.slug,
      substitutedFor: _current.planned.substitutedFor,
      setNumber: _currentSets.length + 1,
      weightKg: parsedWeight == null ? null : weightToKg(parsedWeight, units),
      reps: timed ? null : value,
      seconds: timed ? value : null,
      isWarmup: planned.isWarmup,
    );
    setState(() {
      _setsByPosition.update(
        planned.position,
        (sets) => [...sets, set],
        ifAbsent: () => [set],
      );
      _repsController.text = '${planned.repMax}';
    });

    final completed = _setsByPosition[planned.position]!.length;
    if (completed < planned.sets) {
      _startRest(planned.restSeconds);
    } else {
      _skipRest();
    }
  }

  void _move(int delta) {
    final next = (_index + delta).clamp(0, _exercises.length - 1);
    if (next == _index) {
      return;
    }
    _skipRest();
    setState(() => _index = next);
    _prepareCurrent();
  }

  Future<void> _swap() async {
    if (_currentSets.isNotEmpty) {
      showOomphSnack(
        context,
        'Finish or skip this movement before swapping. Logged sets keep the current exercise.',
        error: true,
      );
      return;
    }
    final controller = context.read<AppController>();
    final adapter = controller.sessionAdapter;
    final location = controller.activeLocation;
    final profile = controller.profile;
    if (adapter == null || location == null || profile == null) {
      return;
    }
    final used = _exercises
        .where((exercise) => exercise.planned.position != _current.planned.position)
        .map((exercise) => exercise.exercise.slug)
        .toSet();
    final options = adapter.substitutesFor(
      _current.exercise,
      location: location,
      profile: profile,
      excludeSlugs: used,
    );
    if (!mounted) {
      return;
    }
    final selected = await showModalBottomSheet<SubstituteOption>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SwapSheet(
        current: _current,
        options: options,
        locationName: location.name,
      ),
    );
    if (selected == null || !mounted) {
      return;
    }
    final replaced = AdaptedExercise(
      planned: _retarget(_current.planned, _current.exercise, selected.exercise),
      exercise: selected.exercise,
      original: _current.original,
      isSubstituted: true,
      missing: false,
      reason: selected.reason,
    );
    setState(() => _exercises[_index] = replaced);
    _prepareCurrent();
    showOomphSnack(
      context,
      '${selected.exercise.name} is now your movement for this session.',
    );
  }

  PlannedExercise _retarget(
    PlannedExercise planned,
    Exercise original,
    Exercise substitute,
  ) {
    final substituted = planned.copyWith(substitutedFor: original.slug);
    if (original.isTimed == substitute.isTimed) {
      return substituted;
    }
    if (substitute.isTimed) {
      return substituted.copyWith(
        repMin: 30,
        repMax: 45,
        restSeconds: 15,
        notes: 'Hold for 30–45 seconds.',
      );
    }
    return substituted.copyWith(
      repMin: 8,
      repMax: 12,
      restSeconds: 60,
      notes: 'Use reps for this version.',
    );
  }

  Future<void> _finish() async {
    if (_saving) {
      return;
    }
    if (_totalLoggedSets == 0) {
      showOomphSnack(
        context,
        'Log at least one set before finishing.',
        error: true,
      );
      return;
    }
    _skipRest();
    final duration = DateTime.now().difference(_startedAt);
    final setWord = _totalLoggedSets == 1 ? 'set' : 'sets';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: const Text('Save this workout?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You logged $_totalLoggedSets $setWord in ${formatMinutes(duration.inMinutes.clamp(1, 999))}.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'This will mark ${widget.day.focus} complete and update your progress.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep training'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Save workout'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _saving = true);
    final controller = context.read<AppController>();
    final location = controller.activeLocation;
    final allSets = _setsByPosition.values
        .expand((sets) => sets)
        .toList(growable: false);
    final session = WorkoutSessionRecord(
      id: _uuid.v4(),
      programId: controller.program?.id,
      dayId: widget.day.id,
      locationId: location?.id,
      locationName: location?.name ?? 'Training spot',
      startedAt: _startedAt,
      completedAt: DateTime.now(),
      durationSeconds: duration.inSeconds,
      sets: allSets,
    );
    try {
      await controller.saveSession(session);
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Workout saved. $_totalLoggedSets $setWord and ${_totalVolumeKg > 0 ? '${(_totalVolumeKg).round()} kg' : '${duration.inMinutes.clamp(1, 999)} min'} logged.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showOomphSnack(
          context,
          'Could not save this workout locally. Please try again.',
          error: true,
        );
      }
    }
  }

  Future<void> _requestClose() async {
    if (_totalLoggedSets == 0) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this workout?'),
        content: const Text(
          'Your logged sets have not been saved. Leave anyway?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep training'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<OomphColors>()!;
    final planned = _current.planned;
    final logged = _currentSets.length;
    final target = planned.sets;
    final allDone = logged >= target;
    final units = context.watch<AppController>().profile?.unitSystem ?? UnitSystem.kg;
    final timed = _current.exercise.isTimed;
    final overall = _exercises.isEmpty
        ? 0.0
        : ((_index + (logged / target).clamp(0, 1)) / _exercises.length)
            .clamp(0.0, 1.0);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _requestClose();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close workout',
            onPressed: _requestClose,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(
            '${_index + 1} of ${_exercises.length} · ${blockLabel(planned.block)}',
            style: theme.textTheme.titleSmall,
          ),
          actions: [
            IconButton(
              tooltip: 'Finish early',
              onPressed: _saving ? null : _finish,
              icon: const Icon(Icons.flag_outlined),
            ),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: LinearProgressIndicator(
              value: overall,
              minHeight: 5,
              backgroundColor: theme.colorScheme.surfaceContainerHigh,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            children: [
              Row(
                children: [
                  Pill(
                    label: blockLabel(planned.block),
                    tone: planned.isWarmup ? PillTone.tertiary : PillTone.primary,
                    dense: true,
                  ),
                  const Spacer(),
                  Text(
                    '${widget.day.focus} · Week ${widget.day.weekNumber}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () => showExerciseDetail(context, _current.exercise),
                child: PatternArtwork(
                  pattern: _current.exercise.pattern,
                  height: 146,
                  label: 'TAP FOR FORM CUES',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _current.exercise.name,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${prescriptionText(exercise: _current.exercise, repMin: planned.repMin, repMax: planned.repMax, sets: planned.sets)} · rest ${planned.restSeconds}s',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'How to do this',
                    onPressed: () =>
                        showExerciseDetail(context, _current.exercise),
                    icon: const Icon(Icons.info_outline_rounded),
                  ),
                ],
              ),
              if (_current.isSubstituted) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.patternGradients['mobility']?.first
                        .withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.auto_fix_high_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurface,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Swapped from ${_current.original.name}. ${_current.reason ?? ''}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_current.exercise.cues.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 18,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _current.exercise.cues.take(2).join(' '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              Row(
                children: [
                  Text('Your sets', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    '$logged of $target logged',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < target; i++)
                _SetRow(
                  number: i + 1,
                  target: timed
                      ? '${planned.repMin}–${planned.repMax} sec'
                      : '${planned.repMin}–${planned.repMax} reps',
                  record: i < logged ? _currentSets[i] : null,
                  units: units,
                ),
              const SizedBox(height: 18),
              if (!allDone)
                OomphCard(
                  padding: const EdgeInsets.all(16),
                  color: theme.colorScheme.surfaceContainerLow,
                  borderColor: Colors.transparent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Log set ${logged + 1}',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _weightController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Weight',
                                suffixText: units.shortLabel,
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _repsController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onSubmitted: (_) => _logSet(),
                              decoration: InputDecoration(
                                labelText: timed ? 'Seconds' : 'Reps',
                                suffixText: timed ? 'sec' : null,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _logSet,
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Log this set'),
                      ),
                    ],
                  ),
                )
              else
                OomphCard(
                  color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
                  borderColor: Colors.transparent,
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'All planned sets logged. Move on when you are ready.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _swap,
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: const Text('Swap'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _totalLoggedSets == 0 && _index == 0
                          ? null
                          : () => _move(-1),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Previous'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_restRemaining > 0) ...[
                _RestBar(
                  remaining: _restRemaining,
                  total: _restTotal,
                  onAdd: _addRest,
                  onSkip: _skipRest,
                ),
                const SizedBox(height: 8),
              ],
              FilledButton(
                onPressed: _saving ? null : (_isLast ? _finish : () => _move(1)),
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : Text(_isLast ? 'Finish workout' : 'Next movement'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.number,
    required this.target,
    required this.record,
    required this.units,
  });

  final int number;
  final String target;
  final SetRecord? record;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = record != null;
    final value = record == null
        ? null
        : record!.seconds != null
            ? '${record!.seconds} sec'
            : '${record!.reps} reps${record!.weightKg != null ? ' · ${formatWeight(record!.weightKg!, units)}' : ''}';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: done
            ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.38)
            : theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: done
              ? Colors.transparent
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: done
                  ? theme.colorScheme.secondary
                  : theme.colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: done
                  ? Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: theme.colorScheme.onSecondary,
                    )
                  : Text(
                      '$number',
                      style: theme.textTheme.labelMedium?.copyWith(fontSize: 11),
                    ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text('Set $number', style: theme.textTheme.bodyMedium),
          ),
          Text(
            value ?? target,
            style: theme.textTheme.bodySmall?.copyWith(
              color: done
                  ? theme.colorScheme.onSecondaryContainer
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: done ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _RestBar extends StatelessWidget {
  const _RestBar({
    required this.remaining,
    required this.total,
    required this.onAdd,
    required this.onSkip,
  });

  final int remaining;
  final int total;
  final VoidCallback onAdd;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minutes = remaining ~/ 60;
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(
            Icons.timer_outlined,
            size: 20,
            color: theme.colorScheme.onInverseSurface,
          ),
          const SizedBox(width: 8),
          Text(
            'Rest $minutes:$seconds',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onInverseSurface,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : remaining / total,
                minHeight: 4,
                backgroundColor:
                    theme.colorScheme.onInverseSurface.withValues(alpha: 0.18),
                valueColor: AlwaysStoppedAnimation(
                  theme.colorScheme.inversePrimary,
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: onAdd,
            child: Text(
              '+15s',
              style: TextStyle(color: theme.colorScheme.inversePrimary),
            ),
          ),
          TextButton(
            onPressed: onSkip,
            child: Text(
              'Skip',
              style: TextStyle(color: theme.colorScheme.onInverseSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwapSheet extends StatelessWidget {
  const _SwapSheet({
    required this.current,
    required this.options,
    required this.locationName,
  });

  final AdaptedExercise current;
  final List<SubstituteOption> options;
  final String locationName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Swap this movement', style: theme.textTheme.titleLarge),
            const SizedBox(height: 5),
            Text(
              'Equipment-aware options for $locationName. Your sets and targets are retargeted when needed.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            if (options.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No compatible substitutions for this equipment.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final option in options)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: PatternTile(pattern: option.exercise.pattern),
                        title: Text(option.exercise.name),
                        subtitle: Text(option.reason),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).pop(option),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
