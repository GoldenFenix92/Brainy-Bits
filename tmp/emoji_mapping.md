# Propuesta de Reemplazo de Emojis por Iconos Profesionales

Para un proyecto Flutter profesional, se recomienda usar fuentes de iconos o SVGs en lugar de caracteres emoji directamente en el código. Esto asegura consistencia visual en todas las plataformas (iOS, Android, Web) y mayor control sobre el diseño.

Libreía sugerida: **`fluentui_system_icons`** o **`lucide_icons`** para el sistema base y **`font_awesome_flutter`** para iconos ilustrativos.

## Mapeo de Emojis a Iconos (Propuesta)

| Emoji Actual | Significado | Reemplazo Sugerido (Fluent/Material) | Comando en Código |
| :--- | :--- | :--- | :--- |
| ⭐ | Puntaje / Favorito | `FluentIcons.star_24_filled` | `Icon(FluentIcons.star_24_filled, color: Colors.amber)` |
| ❤️ | Vidas / Salud | `FluentIcons.heart_24_filled` | `Icon(FluentIcons.heart_24_filled, color: Colors.red)` |
| ➡️ | Siguiente / Acción | `FluentIcons.arrow_right_24_filled` | `Icon(FluentIcons.arrow_right_24_filled)` |
| 🎉 | Celebración | `FluentIcons.celebration_24_filled` | `Icon(FluentIcons.celebration_24_filled)` |
| 🏆 | Trofeo / Meta | `FluentIcons.trophy_24_filled` | `Icon(FluentIcons.trophy_24_filled)` |
| 🎈 | Globos (Juego) | `Icons.circle` (Con Bordes) | `Custom Icon / Lottie Asset` |
| 🐱 | Gato (Animales) | `FluentIcons.animal_cat_24_regular` | `Icon(FluentIcons.animal_cat_24_regular)` |
| 🐶 | Perro (Animales) | `FluentIcons.animal_dog_24_regular` | `Icon(FluentIcons.animal_dog_24_regular)` |
| ☀️ | Sol | `FluentIcons.weather_sunny_24_filled` | `Icon(FluentIcons.weather_sunny_24_filled)` |
| 🌙 | Luna | `FluentIcons.weather_moon_24_filled` | `Icon(FluentIcons.weather_moon_24_filled)` |

### Estrategia Profesional Recomendada:
1. **No usar caracteres unicode directamente**: Crea una clase `AppIcons` con constantes.
2. **Paquetes sugeridos**: `pub add fluentui_system_icons` o `pub add lucide_icons`.
3. **Animales y Objetos**: Para el banco de palabras, lo más profesional es usar **Lottie** o **SVGs** de alta calidad (como los de *Flaticon*) en lugar de fuentes de iconos, para mantener el estilo infantil y colorido.

---
*Archivo temporal generado para revisión de arquitectura.*
