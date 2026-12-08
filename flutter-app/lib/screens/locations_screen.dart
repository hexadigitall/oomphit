import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../app/app_controller.dart';
import '../models/enums.dart';
import '../models/location.dart';
import '../ui/widgets.dart';

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final locations = controller.locations;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training locations'),
        actions: [
          IconButton(
            tooltip: 'Add a location',
            onPressed: locations.length >= 6
                ? null
                : () => _addLocation(context, controller),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.alt_route_rounded,
                  size: 22,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'One plan, different places',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Set the equipment each place actually has. Your next session keeps its intent and swaps only what is missing.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          for (final location in locations)
            _LocationCard(
              location: location,
              isActive: location.id == controller.activeLocationId,
              onActivate: () async {
                await controller.setActiveLocation(location.id);
                if (context.mounted) {
                  showOomphSnack(
                    context,
                    '${location.name} is now your active training space.',
                  );
                }
              },
              onEdit: () => _editLocation(context, controller, location),
            ),
          if (locations.length < 6) ...[
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () => _addLocation(context, controller),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add another place'),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'You can keep up to six places. Equipment changes affect future sessions, not completed history.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addLocation(
    BuildContext context,
    AppController controller,
  ) async {
    final draft = await _openEditor(context, null);
    if (draft == null || !context.mounted) {
      return;
    }
    final updated = [...controller.locations, draft.location];
    await controller.saveLocations(updated);
    await controller.setActiveLocation(draft.location.id);
    if (context.mounted) {
      showOomphSnack(
        context,
        '${draft.location.name} added and set as your active location.',
      );
    }
  }

  Future<void> _editLocation(
    BuildContext context,
    AppController controller,
    LocationProfile location,
  ) async {
    final draft = await _openEditor(context, location);
    if (draft == null || !context.mounted) {
      return;
    }
    if (draft.deleted) {
      if (controller.locations.length <= 1) {
        showOomphSnack(
          context,
          'Keep at least one training location.',
          error: true,
        );
        return;
      }
      final updated = controller.locations
          .where((item) => item.id != location.id)
          .toList(growable: false);
      await controller.saveLocations(updated);
      if (context.mounted) {
        showOomphSnack(context, '${location.name} removed.');
      }
      return;
    }
    final updated = controller.locations
        .map((item) => item.id == location.id ? draft.location : item)
        .toList(growable: false);
    await controller.saveLocations(updated);
    if (context.mounted) {
      showOomphSnack(context, '${draft.location.name} updated.');
    }
  }

  Future<_LocationDraft?> _openEditor(
    BuildContext context,
    LocationProfile? existing,
  ) {
    return showModalBottomSheet<_LocationDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.93,
        child: _LocationEditor(existing: existing),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.location,
    required this.isActive,
    required this.onActivate,
    required this.onEdit,
  });

  final LocationProfile location;
  final bool isActive;
  final VoidCallback onActivate;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final equipment = location.equipment
        .where((item) => item != 'bodyweight')
        .map(equipmentLabel)
        .toList(growable: false);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OomphCard(
        padding: const EdgeInsets.all(15),
        borderColor:
            isActive ? theme.colorScheme.primary.withValues(alpha: 0.55) : null,
        color: isActive
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.25)
            : null,
        onTap: onActivate,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    iconForLocation(location.type),
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              location.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          if (isActive) ...[
                            const SizedBox(width: 7),
                            const Pill(
                              label: 'Active',
                              tone: PillTone.primary,
                              dense: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${location.type.label} · ${location.equipment.length} equipment options',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit ${location.name}',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              ],
            ),
            if (equipment.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final label in equipment.take(4))
                    Pill(label: label, tone: PillTone.neutral, dense: true),
                  if (equipment.length > 4)
                    Pill(
                      label: '+${equipment.length - 4}',
                      tone: PillTone.neutral,
                      dense: true,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LocationDraft {
  const _LocationDraft({required this.location, this.deleted = false});

  final LocationProfile location;
  final bool deleted;
}

class _LocationEditor extends StatefulWidget {
  const _LocationEditor({this.existing});

  final LocationProfile? existing;

  @override
  State<_LocationEditor> createState() => _LocationEditorState();
}

class _LocationEditorState extends State<_LocationEditor> {
  static const _uuid = Uuid();

  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late LocationType _type = widget.existing?.type ?? LocationType.home;
  late final Set<String> _equipment = {
    'bodyweight',
    ...(widget.existing?.equipment ??
        LocationProfile.presetEquipment(LocationType.home)),
  };
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setType(LocationType type) {
    setState(() {
      _type = type;
      _equipment
        ..clear()
        ..addAll(LocationProfile.presetEquipment(type));
    });
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Give this place a name.');
      return;
    }
    final location = LocationProfile(
      id: widget.existing?.id ?? _uuid.v4(),
      name: name,
      type: _type,
      equipment: _equipment.toList(growable: false),
      isActive: widget.existing?.isActive ?? true,
    );
    Navigator.of(context).pop(_LocationDraft(location: location));
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${widget.existing!.name}?'),
        content: const Text(
          'Future sessions will not use this place. Your workout history stays.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(
        _LocationDraft(location: widget.existing!, deleted: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.existing == null
                            ? 'Add a training place'
                            : 'Edit training place',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (widget.existing != null)
                      IconButton(
                        tooltip: 'Remove location',
                        onPressed: _delete,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: theme.colorScheme.error,
                        ),
                      ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    hintText: 'Gym, Home, Hotel, Parent’s house…',
                    errorText: _nameError,
                    prefixIcon: const Icon(Icons.place_outlined),
                  ),
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                ),
                const SizedBox(height: 22),
                Text('Place type', style: theme.textTheme.titleMedium),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final type in LocationType.values)
                      ChoiceChip(
                        avatar: Icon(
                          iconForLocation(type),
                          size: 16,
                          color: _type == type
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        label: Text(type.label),
                        selected: _type == type,
                        onSelected: (_) => _setType(type),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('Equipment available', style: theme.textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(
                  'We always include bodyweight. Select everything you can actually use at this place.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final item in EquipmentType.values)
                      if (item != EquipmentType.bodyweight)
                        FilterChip(
                          label: Text(item.label),
                          selected: _equipment.contains(item.apiValue),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _equipment.add(item.apiValue);
                              } else {
                                _equipment.remove(item.apiValue);
                              }
                            });
                          },
                        ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer.withValues(
                      alpha: 0.4,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Fewer, honest options produce better sessions than equipment you cannot use.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FilledButton(
              onPressed: _save,
              child: Text(
                widget.existing == null ? 'Add location' : 'Save changes',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
