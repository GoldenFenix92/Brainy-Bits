import 'dart:convert';
import 'package:uuid/uuid.dart';

class Profile {
  final String id;
  final String name;
  final int age;
  final String avatarUrl; // Usaremos emojis como avatares simples al principio
  final String? localAvatarPath; // Ruta local de la imagen seleccionada
  final int score;
  final int coins;
  final Map<String, int> unlockedLevels;
  final Map<String, bool> tutorialsShown;
  final Map<String, int> inventory;

  Profile({
    String? id,
    required this.name,
    required this.age,
    this.avatarUrl = 'assets/images/game/objects/baby.svg',
    this.localAvatarPath,
    this.score = 0,
    this.coins = 0,
    Map<String, int>? unlockedLevels,
    Map<String, bool>? tutorialsShown,
    Map<String, int>? inventory,
  })  : id = id ?? const Uuid().v4(),
        unlockedLevels = unlockedLevels ?? {},
        tutorialsShown = tutorialsShown ?? {},
        inventory = inventory ?? {};

  // Permite copiar el perfil modificando solo los parámetros que necesites
  Profile copyWith({
    String? name,
    int? age,
    String? avatarUrl,
    String? localAvatarPath,
    int? score,
    int? coins,
    Map<String, int>? unlockedLevels,
    Map<String, bool>? tutorialsShown,
    Map<String, int>? inventory,
  }) {
    return Profile(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      localAvatarPath: localAvatarPath ?? this.localAvatarPath,
      score: score ?? this.score,
      coins: coins ?? this.coins,
      unlockedLevels: unlockedLevels ?? Map.from(this.unlockedLevels),
      tutorialsShown: tutorialsShown ?? Map.from(this.tutorialsShown),
      inventory: inventory ?? Map.from(this.inventory),
    );
  }

  // Convertir a Map para guardar en JSON (SharedPreferences)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'avatarUrl': avatarUrl,
      'localAvatarPath': localAvatarPath,
      'score': score,
      'coins': coins,
      'unlockedLevels': unlockedLevels,
      'tutorialsShown': tutorialsShown,
      'inventory': inventory,
    };
  }

  // Crear desde Map
  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      age: map['age']?.toInt() ?? 0,
      avatarUrl: map['avatarUrl'] ?? 'assets/images/game/objects/baby.svg',
      localAvatarPath: map['localAvatarPath'],
      score: map['score']?.toInt() ?? 0,
      coins: map['coins']?.toInt() ?? 0,
      unlockedLevels: Map<String, int>.from(map['unlockedLevels'] ?? {}),
      tutorialsShown: Map<String, bool>.from(map['tutorialsShown'] ?? {}),
      inventory: Map<String, int>.from(map['inventory'] ?? {}),
    );
  }

  String toJson() => json.encode(toMap());

  factory Profile.fromJson(String source) =>
      Profile.fromMap(json.decode(source));
}
