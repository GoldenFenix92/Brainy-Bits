import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/app_assets.dart';
import '../../main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/profile.dart';
import '../../providers/app_state_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../dev/svg_gallery_screen.dart';
import '../dev/notifications_test_screen.dart';

class AdultSettingsScreen extends ConsumerStatefulWidget {
  const AdultSettingsScreen({super.key});

  @override
  ConsumerState<AdultSettingsScreen> createState() =>
      _AdultSettingsScreenState();
}

class _AdultSettingsScreenState extends ConsumerState<AdultSettingsScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String _selectedAvatar = AppAssets.objBaby;
  String? _localImagePath;
  Profile? _editingProfile;
  bool _isPickingImage = false;

  final List<String> _avatars = [
    AppAssets.objBaby,
    AppAssets.objAstronaut,
    AppAssets.objFairy,
    AppAssets.objRobot,
    AppAssets.objAlien,
    AppAssets.objUfoSpaceship,
  ];

  Future<void> _pickImage() async {
    if (_isPickingImage) return;
    
    setState(() {
      _isPickingImage = true;
    });

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        String savedPath = pickedFile.path;

        if (!kIsWeb) {
          try {
            // 1. Recortar imagen
            final croppedFile = await ImageCropper().cropImage(
            sourcePath: pickedFile.path,
            aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
            compressQuality: 80,
            maxWidth: 500,
            maxHeight: 500,
            uiSettings: [
              AndroidUiSettings(
                toolbarTitle: 'Ajustar Foto',
                toolbarColor: Colors.blueGrey,
                toolbarWidgetColor: Colors.white,
                initAspectRatio: CropAspectRatioPreset.square,
                lockAspectRatio: true,
              ),
              IOSUiSettings(
                title: 'Ajustar Foto',
                aspectRatioLockEnabled: true,
                resetButtonHidden: true,
                aspectRatioPickerButtonHidden: true,
              ),
            ],
          );

          if (croppedFile != null) {
            // 2. Guardar imagen recortada
            final directory = await getApplicationDocumentsDirectory();
            final profilesDir = Directory('${directory.path}/BrainyBitsAvatars');
            if (!await profilesDir.exists()) {
              await profilesDir.create(recursive: true);
            }
            final extension = p.extension(croppedFile.path); // usually .jpg
            final newFileName =
                '${DateTime.now().millisecondsSinceEpoch}$extension';
            final savedImage = await File(croppedFile.path)
                .copy('${profilesDir.path}/$newFileName');
            savedPath = savedImage.path;
          } else {
            return; // El usuario canceló el recorte
          }
        } catch (e) {
          debugPrint('Error recortando/guardando imagen: $e');
        }
      }

        setState(() {
          _localImagePath = savedPath;
        });
      }
    } finally {
      applyDeviceOrientation();
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _startEditing(Profile profile) {
    setState(() {
      _editingProfile = profile;
      _nameController.text = profile.name;
      _ageController.text = profile.age.toString();
      _selectedAvatar = profile.avatarUrl;
      _localImagePath = profile.localAvatarPath;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editingProfile = null;
      _nameController.clear();
      _ageController.clear();
      _selectedAvatar = AppAssets.objBaby;
      _localImagePath = null;
    });
  }

  void _saveProfile() {
    final name = _nameController.text.trim();
    final age = int.tryParse(_ageController.text) ?? 5;

    if (name.isNotEmpty) {
      try {
        if (_editingProfile != null) {
          // Update existing
          ref.read(profilesProvider.notifier).updateProfile(
            _editingProfile!.copyWith(
              name: name,
              age: age,
              avatarUrl: _selectedAvatar,
              localAvatarPath: _localImagePath,
            )
          );
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil actualizado exitosamente')));
        } else {
          // Add new
          ref.read(profilesProvider.notifier).addProfile(Profile(
              name: name,
              age: age,
              avatarUrl: _selectedAvatar,
              localAvatarPath: _localImagePath));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perfil creado exitosamente')));
        }

        _cancelEditing();
        FocusScope.of(context).unfocus();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(profilesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración para Padres'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            if (profiles.length < 2 || _editingProfile != null) ...[
              Text(
                _editingProfile != null ? 'Editar Perfil' : 'Añadir nuevo perfil infantil',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del niño/a',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Edad (años)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.cake),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Selecciona Avatar:'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.blueGrey.shade100,
                      backgroundImage: _localImagePath != null
                          ? (kIsWeb
                              ? NetworkImage(_localImagePath!) as ImageProvider
                              : FileImage(File(_localImagePath!)))
                          : null,
                      child: _localImagePath == null
                          ? const Icon(Icons.camera_alt, size: 30)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Wrap(
                        spacing: 10,
                        children: _avatars
                            .map((av) => ChoiceChip(
                                  label: SvgPicture.asset(av, width: 32, height: 32),
                                  selected: _selectedAvatar == av &&
                                      _localImagePath == null,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() {
                                        _selectedAvatar = av;
                                        _localImagePath =
                                            null; // Si elige emoji, borra imagen
                                      });
                                    }
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity, // Ocupa todo el ancho
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          padding: const EdgeInsets.all(15),
                        ),
                        icon: const Icon(Icons.save, color: Colors.white),
                        label: Text(_editingProfile != null ? 'Actualizar' : 'Guardar',
                            style: const TextStyle(color: Colors.white, fontSize: 16)),
                        onPressed: _saveProfile,
                      ),
                    ),
                    if (_editingProfile != null) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(15),
                          ),
                          icon: const Icon(Icons.cancel, color: Colors.black54),
                          label: const Text('Cancelar',
                              style: TextStyle(color: Colors.black54, fontSize: 16)),
                          onPressed: _cancelEditing,
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange)),
                child: const Text(
                  'Has alcanzado el límite máximo de 2 perfiles.\nPara agregar uno nuevo, debes eliminar alguno existente.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.deepOrange),
                ),
              ),
              ],
            const Divider(height: 40, thickness: 2),
            
            // --- NUEVO COMPONENTE: Control de Volumen de Música de Fondo ---
            const Text(
              'Ajustes de Sistema',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            ref.watch(bgmProvider) == 0.0 ? Icons.volume_off : Icons.music_note,
                            color: Colors.deepPurple,
                          ),
                          onPressed: () {
                            ref.read(bgmProvider.notifier).toggleMute();
                          },
                        ),
                        const SizedBox(width: 10),
                        const Text('Volumen de la Música', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text('${(ref.watch(bgmProvider) * 100).toInt()}%'),
                      ],
                    ),
                    Slider(
                      value: ref.watch(bgmProvider),
                      min: 0.0,
                      max: 1.0,
                      activeColor: Colors.deepPurple,
                      inactiveColor: Colors.deepPurple.shade100,
                      onChanged: (val) {
                        ref.read(bgmProvider.notifier).setVolume(val);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            ref.watch(sfxProvider) == 0.0 ? Icons.volume_off : Icons.volume_up,
                            color: Colors.orange,
                          ),
                          onPressed: () {
                            ref.read(sfxProvider.notifier).toggleMute();
                          },
                        ),
                        const SizedBox(width: 10),
                        const Text('Efectos de Sonido', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text('${(ref.watch(sfxProvider) * 100).toInt()}%'),
                      ],
                    ),
                    Slider(
                      value: ref.watch(sfxProvider),
                      min: 0.0,
                      max: 1.0,
                      activeColor: Colors.orange,
                      inactiveColor: Colors.orange.shade100,
                      onChanged: (val) {
                        ref.read(sfxProvider.notifier).setVolume(val);
                      },
                    ),
                  ],
                ),
              ),
            ),

            const Divider(height: 40, thickness: 2),
            const Text(
              'Estadísticas y Progreso (Perfiles actuales)',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            profiles.isEmpty
                ? const Text('Aún no hay perfiles.')
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: profiles.length,
                    itemBuilder: (context, index) {
                        final profile = profiles[index];
                        return Card(
                          child: ListTile(
                            leading: profile.localAvatarPath != null
                                ? CircleAvatar(
                                    backgroundImage: kIsWeb
                                        ? NetworkImage(profile.localAvatarPath!)
                                            as ImageProvider
                                        : FileImage(
                                            File(profile.localAvatarPath!)),
                                    radius: 25)
                                : SvgPicture.asset(profile.avatarUrl, width: 60, height: 60),
                            title: Text(profile.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text('${profile.age} años'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text('Puntos', style: TextStyle(fontSize: 12)),
                                        const SizedBox(width: 4),
                                        SvgPicture.asset(AppAssets.uiScoreStar, width: 14, height: 14),
                                      ],
                                    ),
                                    Text('${profile.score}',
                                        style: const TextStyle(
                                            fontSize: 18,
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.refresh,
                                      color: Colors.blue),
                                  tooltip: 'Reiniciar Puntos',
                                  onPressed: () {
                                    ref
                                        .read(profilesProvider.notifier)
                                        .resetScore(profile.id);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.orange),
                                  tooltip: 'Editar Perfil',
                                  onPressed: () {
                                    _startEditing(profile);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  tooltip: 'Eliminar Perfil',
                                  onPressed: () {
                                    showDialog(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                                title: const Text(
                                                    'Eliminar Perfil'),
                                                content: Text(
                                                    '¿Estás seguro de que deseas eliminar permanentemente a ${profile.name}? perderá todos sus puntos.'),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(ctx),
                                                      child: const Text(
                                                          'Cancelar')),
                                                  ElevatedButton(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                              backgroundColor:
                                                                  Colors.red,
                                                              foregroundColor:
                                                                  Colors.white),
                                                      onPressed: () {
                                                        ref
                                                            .read(
                                                                profilesProvider
                                                                    .notifier)
                                                            .deleteProfile(
                                                                profile.id);
                                                        Navigator.pop(ctx);
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                                const SnackBar(
                                                                    content: Text(
                                                                        'Perfil eliminado')));
                                                      },
                                                      child: const Text(
                                                          'Eliminar'))
                                                ]));
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            if (kDebugMode) ...[
              const Divider(height: 40, thickness: 2),
              const Text(
                'Herramientas de Desarrollador',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ListTile(
                tileColor: Colors.amber.shade100,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.image_search, color: Colors.amber),
                title: const Text('Galería SVG (Asset Debugger)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Ver todos los assets, sus nombres y categorías.'),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SvgGalleryScreen()));
                },
                trailing: const Icon(Icons.chevron_right),
              ),
              const SizedBox(height: 12),
              ListTile(
                tileColor: Colors.deepPurple.shade50,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.notifications_active, color: Colors.deepPurple),
                title: const Text('Test de Notificaciones', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Visualizar diálogos, overlays y efectos de fin de partida.'),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsTestScreen()));
                },
                trailing: const Icon(Icons.chevron_right),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    ),
    );
  }
}
