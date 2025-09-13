import 'dart:convert';
import 'package:clue_master/features/admin/library/dependency_resolution_dialog.dart';
import 'package:clue_master/features/admin/state/hunt_provider.dart';
import 'package:clue_master/features/admin/widgets/map_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clue_master/core/services/api_service.dart';
import 'package:clue_master/data/models/library_component.dart';
import '../../../data/models/item.dart';
import 'library_component_card.dart';

class LibraryBrowserScreen extends StatefulWidget {
  final Function(LibraryComponent) onImportSelected;
  // NEU: Optionaler Parameter, um die Ansicht auf einen Typ zu beschränken.
  final LibraryComponentType? requiredComponentType;

  const LibraryBrowserScreen({
    super.key,
    required this.onImportSelected,
    this.requiredComponentType,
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
  // Behält den alten State für den Fall, dass kein Typ vorgegeben ist.
  final Set<LibraryComponentType> _selectedTypes = {
    LibraryComponentType.station,
    LibraryComponentType.geofence,
    LibraryComponentType.item,
  };
  
  // NEU: Gibt an, ob die Typ-Filter (ToggleButtons) aktiv sind.
  bool get _isTypeFilterActive => widget.requiredComponentType == null;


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
        // *** HIER IST DIE KORREKTUR ***
        // Wenn ein Typ erforderlich ist, wird nur dieser Typ gematcht.
        // Ansonsten wird der State der ToggleButtons verwendet.
        final typeMatch = widget.requiredComponentType != null
            ? component.type == widget.requiredComponentType
            : _selectedTypes.contains(component.type);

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
    // Diese Funktion wird nur aufgerufen, wenn _isTypeFilterActive true ist.
    setState(() {
      if (_selectedTypes.contains(type)) {
        if (_selectedTypes.length > 1) { // Verhindert das Deaktivieren des letzten Filters
          _selectedTypes.remove(type);
        }
      } else {
        _selectedTypes.add(type);
      }
      _filterComponents();
    });
  }
  
  Future<void> _handleImport(LibraryComponent component) async {
    final huntProvider = Provider.of<HuntProvider>(context, listen: false);
    LibraryComponent componentToImport = component;

    final missingItemIds = huntProvider.checkForDependencies(component);
    if (missingItemIds.isNotEmpty) {
      final result = await showDialog<DependencyResolutionResult>(
        context: context,
        builder: (_) => DependencyResolutionDialog(
          missingItemIds: missingItemIds,
          existingItems: huntProvider.hunt.items.values.toList(),
        ),
      );

      if (result == null) {
        debugPrint("Import abgebrochen, da Abhängigkeiten nicht aufgelöst wurden.");
        return;
      }
      
      if (!mounted) return;

      final Map<String, String> mappings = {};
      
      for (var entry in result.resolutions.entries) {
          final missingId = entry.key;
          final resolutionId = entry.value;

          if (resolutionId == null) { // "Neu erstellen" wurde gewählt
              final newItem = huntProvider.addNewItem(); 
              final updatedItem = Item(
                  id: newItem.id,
                  name: 'IMPORT: $missingId',
                  thumbnailPath: 'assets/items/placeholder.png',
                  contentType: ItemContentType.text,
                  content: 'Platzhalter-Item, importiert aus Bibliothek.',
              );
              huntProvider.hunt.items[newItem.id] = updatedItem;
              mappings[missingId] = newItem.id;
          } else { // Ein existierendes Item wurde gewählt
              mappings[missingId] = resolutionId;
          }
      }


      if (component.data != null) {
        String componentJson = json.encode(component.data);
        mappings.forEach((oldId, newId) {
          componentJson = componentJson.replaceAll('"$oldId"', '"$newId"');
        });
        final updatedData = json.decode(componentJson);

        componentToImport = LibraryComponent(
          uuid: component.uuid,
          type: component.type,
          displayName: component.displayName,
          description: component.description,
          tags: component.tags,
          author: component.author,
          createdAt: component.createdAt,
          version: component.version,
          data: updatedData,
        );
      }
    }
    
    if (componentToImport.type == LibraryComponentType.geofence) {
      final result = await Navigator.push<MapPickerResult>(
        context,
        MaterialPageRoute(builder: (_) => const MapPickerScreen()),
      );

      if (result != null && componentToImport.data != null) {
        final updatedData = Map<String, dynamic>.from(componentToImport.data!);
        updatedData['latitude'] = result.point.latitude;
        updatedData['longitude'] = result.point.longitude;
        updatedData['radius'] = result.radius ?? 20.0;
        
        componentToImport = LibraryComponent(
          uuid: componentToImport.uuid,
          type: componentToImport.type,
          displayName: componentToImport.displayName,
          description: componentToImport.description,
          tags: componentToImport.tags,
          author: componentToImport.author,
          createdAt: componentToImport.createdAt,
          version: componentToImport.version,
          data: updatedData,
        );
      } else {
        debugPrint("Import abgebrochen, da Geofence nicht platziert wurde.");
        return;
      }
    }

    widget.onImportSelected(componentToImport);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.requiredComponentType != null
            ? 'Importiere: ${widget.requiredComponentType!.name.toUpperCase()}'
            : 'Baustein-Bibliothek'),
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
                // KORREKTUR: Filterung beim ersten Laden sicherstellen
                if (_filteredComponents.isEmpty && _searchController.text.isEmpty) {
                  _filterComponents();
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
              _isTypeFilterActive ? _selectedTypes.contains(LibraryComponentType.station) : widget.requiredComponentType == LibraryComponentType.station,
              _isTypeFilterActive ? _selectedTypes.contains(LibraryComponentType.geofence) : widget.requiredComponentType == LibraryComponentType.geofence,
              _isTypeFilterActive ? _selectedTypes.contains(LibraryComponentType.item) : widget.requiredComponentType == LibraryComponentType.item,
            ],
            // *** HIER IST DIE KORREKTUR ***
            // Die Buttons werden deaktiviert, wenn ein Typ vorgegeben ist.
            onPressed: _isTypeFilterActive
                ? (index) => _toggleTypeFilter(LibraryComponentType.values[index])
                : null,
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
