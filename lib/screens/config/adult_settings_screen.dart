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
import '../dev/tracing_sandbox_screen.dart';
import '../dev/coin_animation_test_screen.dart';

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
  bool _isCreatingProfile = false;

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
              final directory = await getApplicationDocumentsDirectory();
              final profilesDir =
                  Directory('${directory.path}/BrainyBitsAvatars');
              if (!await profilesDir.exists()) {
                await profilesDir.create(recursive: true);
              }
              final extension = p.extension(croppedFile.path);
              final newFileName =
                  '${DateTime.now().millisecondsSinceEpoch}$extension';
              final savedImage = await File(croppedFile.path).copy(
                  '${profilesDir.path}/$newFileName');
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

  void _startCreating() {
    _cancelForm();
    setState(() {
      _isCreatingProfile = true;
    });
  }

  void _startEditing(Profile profile) {
    setState(() {
      _isCreatingProfile = false;
      _editingProfile = profile;
      _nameController.text = profile.name;
      _ageController.text = profile.age.toString();
      _selectedAvatar = profile.avatarUrl;
      _localImagePath = profile.localAvatarPath;
    });
  }

  void _cancelForm() {
    setState(() {
      _isCreatingProfile = false;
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
              ));
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Perfil actualizado exitosamente')));
        } else {
          // Add new
          ref.read(profilesProvider.notifier).addProfile(Profile(
              name: name,
              age: age,
              avatarUrl: _selectedAvatar,
              localAvatarPath: _localImagePath));
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Perfil creado exitosamente')));
        }

        _cancelForm();
        FocusScope.of(context).unfocus();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showDeleteDialog(Profile profile) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Perfil'),
        content: Text(
            '¿Estás seguro de que deseas eliminar permanentemente a ${profile.name}? Perderá todos sus puntos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white),
            onPressed: () {
              ref.read(profilesProvider.notifier).deleteProfile(profile.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Perfil eliminado')));
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyProfileSlot() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: Colors.blueGrey.shade200, width: 2, style: BorderStyle.solid),
      ),
      color: Colors.blueGrey.shade50,
      child: InkWell(
        onTap: _startCreating,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_add_alt_1,
                  size: 40, color: Colors.blueGrey.shade500),
              const SizedBox(width: 16),
              Text(
                'Añadir Nuevo Perfil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(Profile profile) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                profile.localAvatarPath != null
                    ? CircleAvatar(
                        backgroundImage: kIsWeb
                            ? NetworkImage(profile.localAvatarPath!)
                                as ImageProvider
                            : FileImage(File(profile.localAvatarPath!)),
                        radius: 35)
                    : SvgPicture.asset(profile.avatarUrl,
                        width: 70, height: 70),
                const SizedBox(width: 16),

                // Nombre y edad (Flexible para evitar que colapse verticalmente y cause error visual)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text('${profile.age} años',
                          style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),

                // Puntuación
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Puntos',
                            style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        SvgPicture.asset(AppAssets.uiScoreStar,
                            width: 14, height: 14),
                      ],
                    ),
                    Text(
                      '${profile.score}',
                      style: const TextStyle(
                          fontSize: 22,
                          color: Colors.green,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            // Acciones
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (kDebugMode)
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.blue),
                    tooltip: 'Reiniciar Puntos',
                    onPressed: () {
                      ref.read(profilesProvider.notifier).resetScore(profile.id);
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  tooltip: 'Editar Perfil',
                  onPressed: () => _startEditing(profile),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  tooltip: 'Eliminar Perfil',
                  onPressed: () => _showDeleteDialog(profile),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
              const Text(
                'Perfiles de los Niños',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Formulario de edición/creación
              if (_isCreatingProfile || _editingProfile != null) ...[
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _editingProfile != null
                              ? 'Editar Perfil'
                              : 'Añadir nuevo perfil infantil',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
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
                                        ? NetworkImage(_localImagePath!)
                                            as ImageProvider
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
                                            label: SvgPicture.asset(av,
                                                width: 32, height: 32),
                                            selected: _selectedAvatar == av &&
                                                _localImagePath == null,
                                            onSelected: (selected) {
                                              if (selected) {
                                                setState(() {
                                                  _selectedAvatar = av;
                                                  _localImagePath = null;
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
                          width: double.infinity,
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueGrey,
                                    padding: const EdgeInsets.all(15),
                                  ),
                                  icon: const Icon(Icons.save,
                                      color: Colors.white),
                                  label: Text(
                                      _editingProfile != null
                                          ? 'Actualizar'
                                          : 'Guardar',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 16)),
                                  onPressed: _saveProfile,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.all(15),
                                  ),
                                  icon: const Icon(Icons.cancel,
                                      color: Colors.black54),
                                  label: const Text('Cancelar',
                                      style: TextStyle(
                                          color: Colors.black54, fontSize: 16)),
                                  onPressed: _cancelForm,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // Cajas de perfiles (Máximo 2)
                ...List.generate(2, (index) {
                  if (index < profiles.length) {
                    return _buildProfileCard(profiles[index]);
                  } else {
                    return _buildEmptyProfileSlot();
                  }
                }),
              ],

              const Divider(height: 40, thickness: 2),

              // --- Ajustes de Sistema ---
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
                              ref.watch(bgmProvider) == 0.0
                                  ? Icons.volume_off
                                  : Icons.music_note,
                              color: Colors.deepPurple,
                            ),
                            onPressed: () {
                              ref.read(bgmProvider.notifier).toggleMute();
                            },
                          ),
                          const SizedBox(width: 10),
                          const Text('Volumen de la Música',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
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
                              ref.watch(sfxProvider) == 0.0
                                  ? Icons.volume_off
                                  : Icons.volume_up,
                              color: Colors.orange,
                            ),
                            onPressed: () {
                              ref.read(sfxProvider.notifier).toggleMute();
                            },
                          ),
                          const SizedBox(width: 10),
                          const Text('Efectos de Sonido',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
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

              if (kDebugMode) ...[
                const Divider(height: 40, thickness: 2),
                const Text(
                  'Herramientas de Desarrollador',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: Colors.amber.shade100,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.image_search, color: Colors.amber),
                  title: const Text('Galería SVG (Asset Debugger)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text(
                      'Ver todos los assets, sus nombres y categorías.'),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SvgGalleryScreen()));
                  },
                  trailing: const Icon(Icons.chevron_right),
                ),
                const SizedBox(height: 12),
                ListTile(
                  tileColor: Colors.deepPurple.shade50,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.notifications_active,
                      color: Colors.deepPurple),
                  title: const Text('Test de Notificaciones',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text(
                      'Visualizar diálogos, overlays y efectos de fin de partida.'),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const NotificationsTestScreen()));
                  },
                  trailing: const Icon(Icons.chevron_right),
                ),
                const SizedBox(height: 12),
                ListTile(
                  tileColor: Colors.blue.shade50,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.gesture, color: Colors.blueAccent),
                  title: const Text('Test de Trazos',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text(
                      'Acceso directo a la mecánica de trazado de letras.'),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TracingSandboxScreen()));
                  },
                  trailing: const Icon(Icons.chevron_right),
                ),
                const SizedBox(height: 12),
                ListTile(
                  tileColor: Colors.amber.shade50,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.monetization_on, color: Colors.amber),
                  title: const Text('Test Animación de Monedas',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text(
                      'Prueba de animaciones 3D de monedas y velocidad.'),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CoinAnimationTestScreen()));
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
