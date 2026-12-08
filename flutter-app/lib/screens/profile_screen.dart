import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_controller.dart';
import '../app/theme.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../ui/widgets.dart';
import 'auth_screen.dart';
import 'locations_screen.dart';
import 'paywall_screen.dart';
import 'program_settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final theme = Theme.of(context);
    final profile = controller.profile;
    final progress = controller.progress;
    final name = profile?.displayName?.trim();
    final displayName = (name == null || name.isEmpty) ? 'Your space' : name;
    final initials = _initials(name);
    final units = profile?.unitSystem ?? UnitSystem.kg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('You'),
        actions: [
          IconButton(
            tooltip: 'Edit name',
            onPressed: profile == null ? null : () => _editName(context, controller, profile),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFD9482F), Color(0xFF8F1D14)],
                  ),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 3),
                    Text(
                      controller.isAuthenticated
                          ? (controller.authEmail ?? 'Signed in')
                          : 'Guest mode · saved on this device',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (profile != null) ...[
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        children: [
                          Pill(
                            label: profile.goal.label,
                            icon: iconForGoal(profile.goal),
                            tone: PillTone.primary,
                            dense: true,
                          ),
                          Pill(
                            label: profile.unitSystem.shortLabel,
                            tone: PillTone.neutral,
                            dense: true,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: '${progress.totals.sessions}',
                  label: 'Done',
                  icon: Icons.check_circle_outline_rounded,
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
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  value: '${controller.locations.length}',
                  label: 'Places',
                  icon: Icons.place_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _ProCard(
            isPro: controller.isPro,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PaywallScreen()),
            ),
          ),
          const SizedBox(height: 24),
          const _GroupLabel('Training'),
          OomphCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.tune_rounded,
                  title: 'Plan preferences',
                  subtitle: 'Goal, schedule, session length, limitations',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProgramSettingsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 58, endIndent: 18),
                _SettingsTile(
                  icon: Icons.place_outlined,
                  title: 'Training locations',
                  subtitle: controller.locations.isEmpty
                      ? 'Add your first place'
                      : controller.locations.map((item) => item.name).join(' · '),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LocationsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 58, endIndent: 18),
                _SettingsTile(
                  icon: Icons.straighten_rounded,
                  title: 'Weight units',
                  subtitle: 'Currently ${units.label.toLowerCase()}',
                  onTap: profile == null
                      ? null
                      : () => _chooseUnits(context, controller, profile),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _GroupLabel('Account & sync'),
          OomphCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                if (!controller.isAuthenticated)
                  _SettingsTile(
                    icon: Icons.cloud_upload_outlined,
                    title: 'Back up & sync',
                    subtitle: 'Optional account. Guest data is kept and merged.',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuthScreen(),
                      ),
                    ),
                  )
                else ...[
                  _SettingsTile(
                    icon: Icons.sync_rounded,
                    title: 'Sync now',
                    subtitle: controller.syncPending
                        ? 'Changes are waiting to sync'
                        : 'Everything is up to date',
                    trailing: controller.isSyncing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : null,
                    onTap: controller.isSyncing
                        ? null
                        : () async {
                            final synced = await controller.syncNow();
                            if (context.mounted) {
                              showOomphSnack(
                                context,
                                synced
                                    ? 'Everything is synced.'
                                    : 'Offline. Changes are saved locally.',
                                error: !synced,
                              );
                            }
                          },
                  ),
                  const Divider(height: 1, indent: 58, endIndent: 18),
                  _SettingsTile(
                    icon: Icons.logout_rounded,
                    title: 'Sign out',
                    subtitle: 'Keep this device\'s local training data',
                    onTap: () => _signOut(context, controller),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _GroupLabel('App'),
          OomphCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.dns_outlined,
                  title: 'API server',
                  subtitle: controller.apiBaseUrl,
                  onTap: () => _editApiBaseUrl(context, controller),
                ),
                const Divider(height: 1, indent: 58, endIndent: 18),
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'About Oomph-it!',
                  subtitle:
                      'MVP · ${controller.catalog?.exercises.length ?? 0} exercises · engine v1',
                  onTap: () => _showAbout(context, controller),
                ),
                const Divider(height: 1, indent: 58, endIndent: 18),
                _SettingsTile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Clear local data',
                  subtitle: 'Reset this device and start fresh',
                  destructive: true,
                  onTap: () => _clearData(context, controller),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Move. Sweat. Thrive.',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'O!';
    }
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  Future<void> _editName(
    BuildContext context,
    AppController controller,
    UserProfile profile,
  ) async {
    final text = TextEditingController(text: profile.displayName ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: text,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'First name or nickname'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(text.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    text.dispose();
    if (result == null || !context.mounted) {
      return;
    }
    await controller.updateProfile(
      profile.copyWith(displayName: result.trim()),
    );
    if (context.mounted) {
      showOomphSnack(context, 'Name updated.');
    }
  }

  Future<void> _chooseUnits(
    BuildContext context,
    AppController controller,
    UserProfile profile,
  ) async {
    final selected = await showModalBottomSheet<UnitSystem>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Weight units', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                'This changes how weights are shown and entered. Stored data stays in kilograms.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              for (final units in UnitSystem.values)
                ListTile(
                  leading: Icon(
                    units == UnitSystem.kg
                        ? Icons.scale_rounded
                        : Icons.fitness_center_rounded,
                  ),
                  title: Text(units.label),
                  trailing: profile.unitSystem == units
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(units),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !context.mounted) {
      return;
    }
    await controller.updateProfile(profile.copyWith(unitSystem: selected));
    if (context.mounted) {
      showOomphSnack(context, 'Weights now use ${selected.shortLabel}.');
    }
  }

  Future<void> _editApiBaseUrl(
    BuildContext context,
    AppController controller,
  ) async {
    final text = TextEditingController(text: controller.apiBaseUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API server'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Use the address of your Laravel API. Android emulators usually use 10.0.2.2; iOS simulators and web use localhost.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: text,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Base URL',
                hintText: 'http://10.0.2.2:8000/api',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(text.text),
            child: const Text('Save & test'),
          ),
        ],
      ),
    );
    text.dispose();
    if (result == null || !context.mounted) {
      return;
    }
    final connected = await controller.updateApiBaseUrl(result);
    if (context.mounted) {
      showOomphSnack(
        context,
        connected
            ? 'Connected. Exercise catalog refreshed.'
            : 'Address saved, but the server did not answer. Offline mode is still available.',
        error: !connected,
      );
    }
  }

  Future<void> _signOut(
    BuildContext context,
    AppController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your plan and history stay on this device in guest mode. Sign in again to sync changes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay signed in'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await controller.signOut();
    if (context.mounted) {
      showOomphSnack(context, 'Signed out. Your local data is still here.');
    }
  }

  Future<void> _clearData(
    BuildContext context,
    AppController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear everything on this device?'),
        content: const Text(
          'This removes your local plan, workout history, locations, and sign-in token. If you have an account, server data is not deleted automatically.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep my data'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await controller.clearLocalData();
  }

  void _showAbout(BuildContext context, AppController controller) {
    showAboutDialog(
      context: context,
      applicationName: 'Oomph-it!',
      applicationLegalese: 'Move. Sweat. Thrive.',
      applicationVersion: '1.0.0 MVP',
      children: [
        const SizedBox(height: 12),
        const Text(
          'Oomph-it! builds one equipment-aware 4-week training plan that keeps its intent when you move between gym, home, and travel.',
        ),
        const SizedBox(height: 10),
        Text(
          'This MVP stores your training data locally. Accounts and sync are optional. Billing is not connected yet.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        Text(
          '${controller.catalog?.exercises.length ?? 0} exercises · plan engine v1',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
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

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        size: 21,
        color: destructive ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: destructive ? theme.colorScheme.error : null,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontSize: 11.5,
        ),
      ),
      trailing: trailing ??
          (onTap == null
              ? null
              : Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                )),
    );
  }
}

class _ProCard extends StatelessWidget {
  const _ProCard({required this.isPro, required this.onTap});

  final bool isPro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<OomphColors>()!;
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors.heroGradient,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5C26B).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFF5C26B),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPro ? 'Oomph Pro preview is on' : 'Oomph Pro',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPro
                          ? 'Thank you for evaluating the paid experience.'
                          : 'Planned: more places, deeper progress, future integrations.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
