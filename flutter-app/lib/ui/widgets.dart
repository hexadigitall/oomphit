import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/enums.dart';
import '../models/exercise.dart';
import '../utils/movement.dart';

class AppGap {
  static const xs = SizedBox(height: 6);
  static const sm = SizedBox(height: 10);
  static const md = SizedBox(height: 16);
  static const lg = SizedBox(height: 24);
  static const xl = SizedBox(height: 32);
}

class OomphLogo extends StatelessWidget {
  const OomphLogo({super.key, this.size = 26, this.showMark = true});

  final double size;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Oomph-it!',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showMark) ...[
            BrandMark(size: size + 14),
            const SizedBox(width: 10),
          ],
          RichText(
            text: TextSpan(
              style: theme.textTheme.headlineMedium?.copyWith(
                fontFamily: 'SpaceGrotesk',
                fontSize: size,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
                letterSpacing: -0.8,
              ),
              children: [
                const TextSpan(text: 'Oomph'),
                TextSpan(
                  text: '-it!',
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.3),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD9482F), Color(0xFF8F1D14)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8F1D14).withValues(alpha: 0.24),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          Icons.bolt_rounded,
          color: Colors.white,
          size: size * 0.64,
        ),
      ),
    );
  }
}

class OomphCard extends StatelessWidget {
  const OomphCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = 24,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: borderColor ?? scheme.outlineVariant.withValues(alpha: 0.65),
      ),
    );
    return Material(
      color: color ?? scheme.surfaceContainerLowest,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.actionLabel = 'See all',
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null)
          action!
        else if (onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
      ],
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.tone = PillTone.neutral,
    this.dense = false,
  });

  final String label;
  final IconData? icon;
  final PillTone tone;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (tone) {
      PillTone.primary => (scheme.primaryContainer, scheme.onPrimaryContainer),
      PillTone.secondary => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      PillTone.tertiary => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      PillTone.success => (
          Color.alphaBlend(
            scheme.secondary.withValues(alpha: 0.14),
            scheme.surface,
          ),
          scheme.secondary,
        ),
      PillTone.neutral => (scheme.surfaceContainerHigh, scheme.onSurfaceVariant),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 12,
        vertical: dense ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 13 : 15, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontSize: dense ? 11 : 12,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

enum PillTone { neutral, primary, secondary, tertiary, success }

class PatternArtwork extends StatelessWidget {
  const PatternArtwork({
    super.key,
    required this.pattern,
    this.height = 140,
    this.label,
    this.icon,
    this.compact = false,
  });

  final String pattern;
  final double height;
  final String? label;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<OomphColors>()!;
    final gradient = colors.patternGradients[pattern] ??
        colors.patternGradients['core'] ??
        [Theme.of(context).colorScheme.surfaceContainerHigh, Colors.white];
    final foreground = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.86)
        : const Color(0xFF2A211C);

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 22),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -height * 0.18,
            bottom: -height * 0.26,
            child: Container(
              width: height * 0.78,
              height: height * 0.78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: foreground.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: height * 0.12,
            top: height * 0.1,
            child: Icon(
              icon ?? iconForPattern(pattern),
              size: height * 0.42,
              color: foreground.withValues(alpha: 0.34),
            ),
          ),
          Positioned(
            left: compact ? 12 : 18,
            bottom: compact ? 10 : 16,
            child: Text(
              label ?? patternLabel(pattern).toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    letterSpacing: 1.1,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExerciseListTile extends StatelessWidget {
  const ExerciseListTile({
    super.key,
    required this.exercise,
    this.trailing,
    this.onTap,
    this.subtitle,
    this.dense = false,
  });

  final Exercise exercise;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? subtitle;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: dense ? 8 : 10),
        child: Row(
          children: [
            PatternTile(
              pattern: exercise.pattern,
              size: dense ? 40 : 46,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle ?? '${patternLabel(exercise.pattern)} · ${exercise.equipmentText}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class PatternTile extends StatelessWidget {
  const PatternTile({super.key, required this.pattern, this.size = 46});

  final String pattern;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<OomphColors>()!;
    final gradient = colors.patternGradients[pattern] ??
        colors.patternGradients['core'] ??
        [Theme.of(context).colorScheme.surfaceContainerHigh, Colors.white];
    final foreground = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.86)
        : const Color(0xFF2A211C);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        iconForPattern(pattern),
        size: size * 0.5,
        color: foreground.withValues(alpha: 0.82),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.accent,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OomphCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: accent ?? theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 10,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFamily: 'SpaceGrotesk',
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OomphCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: theme.colorScheme.onPrimaryContainer, size: 28),
          ),
          const SizedBox(height: 16),
          Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[
            const SizedBox(height: 18),
            action!,
          ],
        ],
      ),
    );
  }
}

class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key, this.color});

  final Color? color;

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (_controller.value + index * 0.2) % 1;
            final scale = 0.7 + 0.3 * (1 - (phase - 0.5).abs() * 2);
            return Transform.scale(
              scale: scale,
              child: Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.4 + scale * 0.5),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

IconData iconForPattern(String pattern) {
  switch (pattern) {
    case 'squat':
      return Icons.accessibility_new_rounded;
    case 'hinge':
      return Icons.airline_seat_recline_normal_rounded;
    case 'lunge':
      return Icons.directions_walk_rounded;
    case 'horizontal_push':
      return Icons.front_hand_rounded;
    case 'vertical_push':
      return Icons.vertical_align_top_rounded;
    case 'horizontal_pull':
      return Icons.swap_horiz_rounded;
    case 'vertical_pull':
      return Icons.download_rounded;
    case 'core':
      return Icons.adjust_rounded;
    case 'carry':
      return Icons.fitness_center_rounded;
    case 'cardio':
      return Icons.favorite_rounded;
    case 'mobility':
      return Icons.self_improvement_rounded;
    default:
      return Icons.sports_gymnastics_rounded;
  }
}

IconData iconForLocation(LocationType type) {
  switch (type) {
    case LocationType.gym:
      return Icons.fitness_center_rounded;
    case LocationType.home:
      return Icons.chair_rounded;
    case LocationType.travel:
    case LocationType.hotel:
      return Icons.luggage_rounded;
    case LocationType.outdoor:
      return Icons.park_rounded;
    case LocationType.office:
      return Icons.business_center_rounded;
    case LocationType.other:
      return Icons.place_rounded;
  }
}

IconData iconForGoal(Goal goal) {
  switch (goal) {
    case Goal.strength:
      return Icons.fitness_center_rounded;
    case Goal.muscle:
      return Icons.sports_gymnastics_rounded;
    case Goal.fatLoss:
      return Icons.local_fire_department_rounded;
    case Goal.generalHealth:
      return Icons.favorite_rounded;
    case Goal.mobility:
      return Icons.self_improvement_rounded;
  }
}

void showOomphSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: Theme.of(context).colorScheme.onInverseSurface,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

String formatMinutes(int minutes) {
  if (minutes < 60) {
    return '$minutes min';
  }
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
}

String formatWeight(double kg, UnitSystem units) {
  if (units == UnitSystem.lb) {
    final lb = kg * 2.2046226218;
    return '${lb.toStringAsFixed(lb % 1 == 0 ? 0 : 1)} lb';
  }
  return '${kg.toStringAsFixed(kg % 1 == 0 ? 0 : 1)} kg';
}

double weightToKg(double value, UnitSystem units) {
  return units == UnitSystem.lb ? value / 2.2046226218 : value;
}

String prescriptionText({
  required Exercise? exercise,
  required int repMin,
  required int repMax,
  required int sets,
}) {
  final timed = exercise?.isTimed ?? false;
  final rep = repMin == repMax ? '$repMin' : '$repMin–$repMax';
  return timed ? '$sets × $rep sec' : '$sets × $rep reps';
}

String blockColorLabel(String block) => blockLabel(block);
