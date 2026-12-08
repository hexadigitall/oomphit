import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../ui/widgets.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  _PlanChoice _choice = _PlanChoice.annual;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final theme = Theme.of(context);
    final colors = theme.extension<OomphColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Oomph Pro'),
        actions: [
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () async {
                await controller.setProDemo(!controller.isPro);
                if (context.mounted) {
                  showOomphSnack(
                    context,
                    controller.isPro
                        ? 'Pro preview enabled on this device.'
                        : 'Pro preview disabled.',
                  );
                }
              },
              child: Text(
                controller.isPro
                    ? 'Turn off Pro preview'
                    : 'Enable Pro preview on this device',
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'No payment is taken. Billing is not connected in this MVP.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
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
                    const Pill(
                      label: 'Pro preview',
                      icon: Icons.workspace_premium_rounded,
                      tone: PillTone.neutral,
                      dense: true,
                    ),
                    const Spacer(),
                    if (controller.isPro)
                      const Pill(
                        label: 'Active locally',
                        tone: PillTone.success,
                        dense: true,
                      ),
                  ],
                ),
                const SizedBox(height: 42),
                Text(
                  'More places.\nMore context.\nSame honest plan.',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: colors.heroForeground,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'The free experience is a complete starter plan. Pro is planned for people who train across more places and want deeper progress context.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('The planned split', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TierCard(
                  title: 'Free',
                  price: r'$0',
                  subtitle: 'The habit builder',
                  items: const [
                    'One adaptive 4-week plan',
                    'Set logging and rest timer',
                    'Offline current week',
                    'Three training locations',
                    'Basic progress summary',
                  ],
                  highlighted: false,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TierCard(
                  title: 'Pro',
                  price: r'$4.99',
                  subtitle: 'per month, billed yearly',
                  items: const [
                    'Unlimited training places',
                    'Full plan archive and history',
                    'Advanced progress insights',
                    'Priority exercise swaps',
                    'Future wearable integrations',
                  ],
                  highlighted: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'This build does not enforce the free limits yet. Enabling Pro is a local preview switch for evaluating the paid experience.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          Text('Planned launch pricing', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          _PriceCard(
            title: 'Annual',
            price: r'$29.99',
            caption: r'About $2.50/month. Two months free.',
            badge: 'Best value',
            selected: _choice == _PlanChoice.annual,
            onTap: () => setState(() => _choice = _PlanChoice.annual),
          ),
          const SizedBox(height: 8),
          _PriceCard(
            title: 'Monthly',
            price: r'$4.99',
            caption: 'Cancel anytime when billing launches.',
            selected: _choice == _PlanChoice.monthly,
            onTap: () => setState(() => _choice = _PlanChoice.monthly),
          ),
          const SizedBox(height: 18),
          OomphCard(
            color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.4),
            borderColor: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 19,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pricing principles',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Free training stays useful. No ads. No fake urgency. Local purchasing power pricing at real launch. Cancel in two taps.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                    height: 1.5,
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

enum _PlanChoice { monthly, annual }

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.title,
    required this.price,
    required this.subtitle,
    required this.items,
    required this.highlighted,
  });

  final String title;
  final String price;
  final String subtitle;
  final List<String> items;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: highlighted
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.36)
            : theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted
              ? theme.colorScheme.primary.withValues(alpha: 0.55)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            price,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFamily: 'SpaceGrotesk',
            ),
          ),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10.5,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: highlighted
                        ? theme.colorScheme.primary
                        : theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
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

class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.title,
    required this.price,
    required this.caption,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price;
  final String caption;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3)
          : theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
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
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(title, style: theme.textTheme.titleSmall),
                        if (badge != null) ...[
                          const SizedBox(width: 7),
                          Pill(
                            label: badge!,
                            tone: PillTone.secondary,
                            dense: true,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      caption,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                price,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontFamily: 'SpaceGrotesk',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
