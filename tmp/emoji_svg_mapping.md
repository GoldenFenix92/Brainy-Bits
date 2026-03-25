# Mapeo de Emojis a Archivos SVG (Estrategia Profesional)

Para eliminar los emojis del código y reemplazarlos por imágenes SVG, seguiremos una estructura de carpetas organizada. Cada emoji será reemplazado por una constante en el código que apunte a su respectivo archivo SVG.

## 📁 Estructura de Carpetas Sugerida
- `assets/images/ui/`: Iconos de interfaz (estrellas, flechas, trofeos).
- `assets/images/game/animals/`: Animales del banco de palabras.
- `assets/images/game/food/`: Comida y frutas.
- `assets/images/game/nature/`: Elementos del clima y naturaleza.
- `assets/images/game/objects/`: Objetos, vehículos e instrumentos.

---

## 📋 Lista de Reemplazos

### 1. Iconos de Interfaz (UI)
| Emoji | Nombre sugerido del archivo | Carpeta |
| :--- | :--- | :--- |
| ⭐ | `score_star.svg` | `ui/` |
| 🏆 | `victory_trophy.svg` | `ui/` |
| ➡️ | `arrow_next.svg` | `ui/` |
| 🎉 | `celebration_party.svg` | `ui/` |
| ❤️ | `life_heart.svg` | `ui/` |

### 2. Animales (Game Content)
| Emoji | Nombre sugerido del archivo | Carpeta |
| :--- | :--- | :--- |
| 🐱 | `cat.svg` | `game/animals/` |
| 🐶 | `dog.svg` | `game/animals/` |
| 🐸 | `frog.svg` | `game/animals/` |
| 🐟 | `fish.svg` | `game/animals/` |
| 🐮 | `cow.svg` | `game/animals/` |
| 🐻 | `bear.svg` | `game/animals/` |
| 🦁 | `lion.svg` | `game/animals/` |
| 🐘 | `elephant.svg` | `game/animals/` |
| 🦒 | `giraffe.svg` | `game/animals/` |
| 🦋 | `butterfly.svg` | `game/animals/` |

### 3. Comida y Frutas
| Emoji | Nombre sugerido del archivo | Carpeta |
| :--- | :--- | :--- |
| 🍎 | `apple.svg` | `game/food/` |
| 🍓 | `strawberry.svg` | `game/food/` |
| 🍇 | `grapes.svg` | `game/food/` |
| 🍔 | `burger.svg` | `game/food/` |
| 🍕 | `pizza.svg` | `game/food/` |
| 🍩 | `donut.svg` | `game/food/` |

### 4. Naturaleza y Objetos
| Emoji | Nombre sugerido del archivo | Carpeta |
| :--- | :--- | :--- |
| ☀️ | `sun.svg` | `game/nature/` |
| 🌙 | `moon.svg` | `game/nature/` |
| 🌈 | `rainbow.svg` | `game/nature/` |
| 🚀 | `rocket.svg` | `game/objects/` |
| 🎸 | `guitar.svg` | `game/objects/` |
| 🧩 | `puzzle_piece.svg` | `game/objects/` |

---

## 🚀 Implementación en Código

En lugar de escribir `'🐱'`, usaremos una clase de constantes:

```dart
class AppAssets {
  static const String iconStar = 'assets/images/ui/score_star.svg';
  static const String animalCat = 'assets/images/game/animals/cat.svg';
  // ...
}
```

Y en el widget:
```dart
SvgPicture.asset(AppAssets.animalCat, width: 50);
```

### 💡 Recomendación Profesional
Puedes descargar todos estos SVGs de sitios como **Flaticon** o **Storyset** buscando por "Kid icons" o "Flat animals" para que todos tengan el mismo estilo artístico y el juego se vea premium.
