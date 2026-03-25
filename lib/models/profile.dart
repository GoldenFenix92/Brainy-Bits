import 'dart:convert';
import 'package:uuid/uuid.dart';

class Profile {
  final String id;
  final String name;
  final int age;
  final String avatarUrl; // Usaremos emojis como avatares simples al principio
  final String? localAvatarPath; // Ruta local de la imagen seleccionada
  final int score;

  Profile({
    String? id,
    required this.name,
    required this.age,
    this.avatarUrl = 'assets/images/game/objects/baby.svg',
    this.localAvatarPath,
    this.score = 0,
  }) : id = id ?? const Uuid().v4(); // Genera un ID único si no se provee

  // Permite copiar el perfil modificando solo los parámetros que necesites
  Profile copyWith({
    String? name,
    int? age,
    String? avatarUrl,
    String? localAvatarPath,
    int? score,
  }) {
    return Profile(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      localAvatarPath: localAvatarPath ?? this.localAvatarPath,
      score: score ?? this.score,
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
    );
  }

  String toJson() => json.encode(toMap());

  factory Profile.fromJson(String source) =>
      Profile.fromMap(json.decode(source));
}
