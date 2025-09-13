// lib/features/admin/library/library_component_card.dart

import 'package:clue_master/data/models/library_component.dart';
import 'packagepackage:flutter/material.dart';

class LibraryComponentCard extends StatelessWidget {
  final LibraryComponent component;
  final VoidCallback onTap;
  final VoidCallback onImport;

  const LibraryComponentCard({
    super.key,
    required this.component,
    required this.onTap,
    required this.onImport,
  });

  IconData _getIconForType(LibraryComponentType type) {
    switch (type) {
      case LibraryComponentType.station:
        return Icons.list_alt;
      case LibraryComponentType.geofence:
        return Icons.location_on_outlined;
      case LibraryComponentType.item:
        return Icons.inventory_2_outlined;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_getIconForType(component.type), color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      component.displayName,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: onImport,
                    icon: const Icon(Icons.download_for_offline_outlined, size: 16),
                    label: const Text('Import', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                component.description,
                style: theme.textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              if (component.tags.isNotEmpty)
                Wrap(
                  spacing: 6.0,
                  runSpacing: 4.0,
                  children: component.tags.map((tag) {
                    return Chip(
                      label: Text(tag),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      labelStyle: const TextStyle(fontSize: 10),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
