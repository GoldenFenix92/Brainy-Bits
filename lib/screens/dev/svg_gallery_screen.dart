import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/app_assets.dart';

class SvgGalleryScreen extends StatefulWidget {
  const SvgGalleryScreen({super.key});

  @override
  State<SvgGalleryScreen> createState() => _SvgGalleryScreenState();
}

class _SvgGalleryScreenState extends State<SvgGalleryScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Todos';
  List<String> _allSvgPaths = [];
  bool _isLoading = true;

  final List<String> _categories = [
    'Todos',
    'UI',
    'Animales',
    'Comida',
    'Naturaleza',
    'Objetos',
    'Sin Categoría',
  ];

  @override
  void initState() {
    super.initState();
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    setState(() => _isLoading = true);
    final List<String> paths = [];
    
    // 1. Usar el listado principal de AppAssets (Fuertemente tipado y confiable)
    paths.addAll(AppAssets.allAssets);

    // 2. Intentar descubrir otros activos en el manifest por si acaso
    try {
      final manifestContent = await rootBundle.loadString('AssetManifest.json');
      final Map<String, dynamic> manifestMap = json.decode(manifestContent);
      for (var key in manifestMap.keys) {
        if (key.toLowerCase().endsWith('.svg') && !paths.contains(key)) {
          paths.add(key);
        }
      }
    } catch (e) {
      debugPrint('No se pudo leer AssetManifest.json, usando solo AppAssets.');
    }

    // 3. Agregar los propuestos (Versión 2 - Sin Variantes)
    final proposed = [
      'assets/images/game/animals/animal_seahorse.svg',
      'assets/images/game/animals/animal_peacock.svg',
      'assets/images/game/animals/animal_jellyfish.svg',
      'assets/images/game/animals/animal_ostrich.svg',
      'assets/images/game/animals/animal_raccoon.svg',
      'assets/images/game/food/food_blueberries.svg',
      'assets/images/game/food/food_eggplant.svg',
      'assets/images/game/food/food_cheese.svg',
      'assets/images/game/food/food_garlic.svg',
      'assets/images/game/food/food_sushi.svg',
      'assets/images/game/objects/obj_anchor.svg',
      'assets/images/game/objects/obj_binoculars.svg',
      'assets/images/game/objects/obj_compass.svg',
      'assets/images/game/objects/obj_trumpet.svg',
      'assets/images/game/nature/nature_waterfall.svg',
      'assets/images/game/nature/nature_cave.svg',
      'assets/images/game/nature/nature_mushroom.svg',
      'assets/images/game/nature/nature_tornado.svg',
      'assets/images/game/objects/magic_hat.svg',
      'assets/images/ui/icon_hourglass.svg',
      'assets/images/ui/icon_megaphone.svg',
      'assets/images/ui/icon_key.svg',
      'assets/images/ui/icon_shield.svg',
    ];
    for (var p in proposed) { if (!paths.contains(p)) paths.add(p); }

    paths.sort((a, b) => a.compareTo(b));

    setState(() {
      _allSvgPaths = paths.toSet().toList(); // Evitamos duplicados
      _isLoading = false;
    });
  }

  bool _matchesCategory(String assetPath) {
    if (_selectedCategory == 'Todos') return true;
    if (_selectedCategory == 'UI' && assetPath.contains('/ui/')) return true;
    if (_selectedCategory == 'Animales' && assetPath.contains('/animals/')) return true;
    if (_selectedCategory == 'Comida' && assetPath.contains('/food/')) return true;
    if (_selectedCategory == 'Naturaleza' && assetPath.contains('/nature/')) return true;
    if (_selectedCategory == 'Objetos' && assetPath.contains('/objects/')) return true;
    if (_selectedCategory == 'Sin Categoría') {
      return !assetPath.contains('/ui/') &&
             !assetPath.contains('/animals/') &&
             !assetPath.contains('/food/') &&
             !assetPath.contains('/nature/') &&
             !assetPath.contains('/objects/');
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final filteredAssets = _allSvgPaths.where((path) {
      final matchesSearch = path.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _matchesCategory(path);
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auditoría de Assets SVG'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadAssets();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Buscar por path...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.map((cat) {
                            final isSelected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: isSelected,
                                onSelected: (val) {
                                  if (val) setState(() => _selectedCategory = cat);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Mostrando ${filteredAssets.length} de ${_allSvgPaths.length} archivos',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: filteredAssets.length,
                    itemBuilder: (context, index) {
                      final path = filteredAssets[index];
                      return _AssetCard(path: path);
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  final String path;

  const _AssetCard({required this.path});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SvgPicture.asset(
                  path,
                  placeholderBuilder: (context) => const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.orange),
                      SizedBox(height: 4),
                      Text('Error', style: TextStyle(color: Colors.orange, fontSize: 10)),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(),
            Tooltip(
              message: path,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    path.split('/').last,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.indigo,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    path.replaceFirst('assets/', ''),
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.black54,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
