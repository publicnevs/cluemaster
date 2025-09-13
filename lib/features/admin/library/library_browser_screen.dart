// lib/features/admin/library/library_browser_screen.dart

import 'package:clue_master/core/services/api_service.dart';
import 'package:clue_master/data/models/library_component.dart';
import 'package:clue_master/features/admin/library/dependency_resolution_dialog.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/features/admin/widgets/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'library_component_card.dart';

class LibraryBrowserScreen extends StatefulWidget {
  final Function(LibraryComponent) onImportSelected;

  const LibraryBrowserScreen({
    super.key,
    required this.onImportSelected,
  });

  @override
  State<LibraryBrowserScreen> createState() => _LibraryBrowserScreenState();
}

class _LibraryBrowserScreenState extends State<LibraryBrowserScreen> {
  final ApiService _apiService = ApiService();
  Future<List<LibraryComponent>>? _componentsFuture;
  List<LibraryComponent> _allComponents = [];
  List<LibraryComponent> _filteredComponents = [];

  final TextEditingController _searchController = TextEditingController();
  final Set<LibraryComponentType> _selectedTypes = {
    LibraryComponentType.station,
    LibraryComponentType.geofence,
    LibraryComponentType.item,
  };

  @override
  void initState() {
    super.initState();
    _loadComponents();
    _searchController.addListener(_filterComponents);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadComponents() {
    setState(() {
      _componentsFuture = _apiService.getLibraryComponents();
    });
  }

  void _filterComponents() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredComponents = _allComponents.where((component) {
        final typeMatch = _selectedTypes.contains(component.type);
        if (!typeMatch) return false;

        final queryMatch = query.isEmpty ||
            component.displayName.toLowerCase().contains(query) ||
            component.description.toLowerCase().contains(query) ||
            component.tags.any((tag) => tag.toLowerCase().contains(query));
        return queryMatch;
      }).toList();
    });
  }

  void _toggleTypeFilter(LibraryComponentType type) {
    setState(() {
      if (_selectedTypes.contains(type)) {
        if (_selectedTypes.length > 1) {
          _selectedTypes.remove(type);
        }
      } else {
        _selectedTypes.add(type);
      }
      _filterComponents();
    });
  }

  /// Startet den mehrstufigen Import-Prozess.
  Future<void> _handleImport(LibraryComponent component) async {
    final huntProvider = context.read<HuntProvider>();
    final messenger = ScaffoldMessenger.of(context);

    // Schritt 1: Auf Item-Konflikte prüfen
    final missingItems = huntProvider.checkForDependencies(component);

    Map<String, String?>? resolutions;
    if (missingItems.isNotEmpty) {
      final result = await showDialog<DependencyResolutionResult>(
        context: context,
        builder: (_) => DependencyResolutionDialog(
          missingItemIds: missingItems,
          existingItems: huntProvider.hunt.items.values.toList(),
        ),
      );

      if (result == null) {
        messenger.showSnackBar(const SnackBar(content: Text('Import abgebrochen.')));
        return; // User hat abgebrochen
      }
      resolutions = result.resolutions;
    }

    // Schritt 2: Geofence neu platzieren, falls nötig
    if (component.type == LibraryComponentType.geofence) {
      final newPosition = await Navigator.push<MapPickerResult>(
        context,
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const MapPickerScreen(
            initialPoint: LatLng(52.26, 10.52), // Standard-Startpunkt (Braunschweig)
            initialRadius: 20.0,
          ),
        ),
      );

      if (newPosition == null) {
        messenger.showSnackBar(const SnackBar(content: Text('Import abgebrochen.')));
        return; // User hat Karten-Auswahl abgebrochen
      }
      
      // Aktualisiere die Koordinaten im Datenobjekt des Bausteins
      component.data['latitude'] = newPosition.point.latitude;
      component.data['longitude'] = newPosition.point.longitude;
      component.data['radius'] = newPosition.radius ?? 20.0;
    }

    // Schritt 3: Finalen Import mit allen gelösten Konflikten und Anpassungen durchführen
    await huntProvider.importComponent(component, resolutions: resolutions);
    widget.onImportSelected(component);
    
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Baustein-Bibliothek'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadComponents,
            tooltip: 'Neu laden',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: FutureBuilder<List<LibraryComponent>>(
              future: _componentsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Fehler beim Laden: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Die Bibliothek ist leer.'));
                }

                _allComponents = snapshot.data!;
                if (_filteredComponents.isEmpty && _searchController.text.isEmpty) {
                  _filteredComponents = List.from(_allComponents);
                  // Initial sortieren
                  _filteredComponents.sort((a,b) => a.displayName.compareTo(b.displayName));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12.0),
                  itemCount: _filteredComponents.length,
                  itemBuilder: (context, index) {
                    final component = _filteredComponents[index];
                    return LibraryComponentCard(
                      component: component,
                      onTap: () {
                        // TODO: Implement detail view later
                      },
                      onImport: () => _handleImport(component),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Suchen nach Name, Beschreibung oder Tag...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          ToggleButtons(
            isSelected: [
              _selectedTypes.contains(LibraryComponentType.station),
              _selectedTypes.contains(LibraryComponentType.geofence),
              _selectedTypes.contains(LibraryComponentType.item),
            ],
            onPressed: (index) {
              _toggleTypeFilter(LibraryComponentType.values[index]);
            },
            borderRadius: BorderRadius.circular(8),
            children: const [
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Stationen')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Geofences')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Items')),
            ],
          ),
        ],
      ),
    );
  }
}
