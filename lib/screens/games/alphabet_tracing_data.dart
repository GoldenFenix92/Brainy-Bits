import 'package:flutter/material.dart';

class TraceStepDef {
  final Path path;
  final String instruction;
  TraceStepDef(this.path, this.instruction);
}

Path _build(Function(Path) builder) {
  final p = Path();
  builder(p);
  return p;
}

final Map<String, List<TraceStepDef>> kAlphabetTracingPaths = {
  'A': [
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.15)..lineTo(0.25, 0.85)), '1  Arriba hacia abajo'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.15)..lineTo(0.75, 0.85)), '2  Arriba hacia abajo'),
    TraceStepDef(_build((p) => p..moveTo(0.35, 0.5)..lineTo(0.65, 0.5)), '3  Línea del medio'),
  ],
  'a': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.70, 0.40)
      ..cubicTo(0.60, 0.25, 0.35, 0.25, 0.30, 0.50) // Gancho superior y lado izquierdo
      ..cubicTo(0.25, 0.70, 0.35, 0.90, 0.55, 0.85) // Barriga inferior
      ..cubicTo(0.65, 0.82, 0.70, 0.75, 0.70, 0.60) // Cierre de barriga al bastón
    ), '1  La curva'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.70, 0.35)
      ..lineTo(0.70, 0.85)
      ..quadraticBezierTo(0.70, 0.95, 0.80, 0.95) // Colita inferior derecha
    ), '2  Línea y colita'),
  ],
  'B': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Línea vertical baja'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.25, 0.15)
      ..arcToPoint(const Offset(0.25, 0.50), radius: const Radius.circular(1.0), clockwise: true)), '2  Arco superior'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.25, 0.50)
      ..arcToPoint(const Offset(0.25, 0.85), radius: const Radius.circular(1.0), clockwise: true)), '3  Arco inferior'),
  ],
  'b': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Vertical'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.25, 0.50)
      ..arcToPoint(const Offset(0.25, 0.85), radius: const Radius.circular(0.25), clockwise: true)), '2  Círculo'),
  ],
  'C': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.75, 0.25)
      ..arcToPoint(const Offset(0.75, 0.75), radius: const Radius.circular(0.4), clockwise: false)), '1  Media luna'),
  ],
  'c': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.70, 0.45)
      ..arcToPoint(const Offset(0.70, 0.85), radius: const Radius.circular(0.25), clockwise: false)), '1  Curva pequeña'),
  ],
  'D': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.3, 0.85)), '1  Línea vertical baja'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.3, 0.15)
      ..arcToPoint(const Offset(0.3, 0.85), radius: const Radius.circular(0.4), clockwise: true)), '2  Arco grande'),
  ],
  'd': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.75, 0.50)
      ..arcToPoint(const Offset(0.75, 0.85), radius: const Radius.circular(0.25), clockwise: false)), '1  Círculo'),
    TraceStepDef(_build((p) => p..moveTo(0.75, 0.15)..lineTo(0.75, 0.85)), '2  Línea vertical baja'),
  ],
  'E': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.3, 0.85)), '1  Línea vertical baja'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.7, 0.15)), '2  Arriba horizontal'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.50)..lineTo(0.65, 0.50)), '3  Medio horizontal'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.85)..lineTo(0.7, 0.85)), '4  Abajo horizontal'),
  ],
  'e': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.55)..lineTo(0.7, 0.55)), '1  A la derecha'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.7, 0.55)
      ..arcToPoint(const Offset(0.5, 0.35), radius: const Radius.circular(0.22), clockwise: false)
      ..arcToPoint(const Offset(0.3, 0.55), radius: const Radius.circular(0.22), clockwise: false)
      ..arcToPoint(const Offset(0.7, 0.82), radius: const Radius.circular(0.22), clockwise: false)), '2  Del centro y gira'),
  ],
  'F': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.3, 0.85)), '1  Línea vertical baja'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.7, 0.15)), '2  Techo'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.50)..lineTo(0.6, 0.50)), '3  Medio horizontal'),
  ],
  'f': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.6, 0.15)
      ..arcToPoint(const Offset(0.4, 0.35), radius: const Radius.circular(0.15), clockwise: false)
      ..lineTo(0.4, 0.85)), '1  Bastón'),
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.45)..lineTo(0.55, 0.45)), '2  Cruce'),
  ],
  'G': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.75, 0.25)
      ..arcToPoint(const Offset(0.5, 0.85), radius: const Radius.circular(0.4), clockwise: false)
      ..lineTo(0.75, 0.85)
      ..lineTo(0.75, 0.55)
      ..lineTo(0.55, 0.55)), '1  Arco y entra'),
  ],
  'g': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.7, 0.5)
      ..arcToPoint(const Offset(0.7, 0.75), radius: const Radius.circular(0.25), clockwise: false)), '1  Círculo'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.7, 0.5)
      ..lineTo(0.7, 0.85)
      ..arcToPoint(const Offset(0.4, 0.95), radius: const Radius.circular(0.2), clockwise: true)), '2  Gancho abajo'),
  ],
  'H': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Columna izquierda'),
    TraceStepDef(_build((p) => p..moveTo(0.75, 0.15)..lineTo(0.75, 0.85)), '2  Columna derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.50)..lineTo(0.75, 0.50)), '3  Puente medio'),
  ],
  'h': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Vertical'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.25, 0.55)
      ..arcToPoint(const Offset(0.75, 0.55), radius: const Radius.circular(0.25), clockwise: true)
      ..lineTo(0.75, 0.85)), '2  Curva derecha'),
  ],
  'I': [
    TraceStepDef(_build((p) => p..moveTo(0.35, 0.15)..lineTo(0.65, 0.15)), '1  Línea superior'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.15)..lineTo(0.5, 0.85)), '2  Línea vertical'),
    TraceStepDef(_build((p) => p..moveTo(0.35, 0.85)..lineTo(0.65, 0.85)), '3  Línea inferior'),
  ],
  'i': [
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.40)..lineTo(0.5, 0.85)), '1  Línea vertical'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.18)..lineTo(0.5, 0.22)), '2  ¡El punto arriba!'),
  ],
  'J': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.7, 0.15)), '1  Techo'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.5, 0.15)
      ..lineTo(0.5, 0.75)
      ..arcToPoint(const Offset(0.2, 0.75), radius: const Radius.circular(0.2), clockwise: true)), '2  Bastón abajo'),
  ],
  'j': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.5, 0.45)
      ..lineTo(0.5, 0.85)
      ..arcToPoint(const Offset(0.2, 0.85), radius: const Radius.circular(0.15), clockwise: true)), '1  Bastón abajo'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.18)..lineTo(0.5, 0.22)), '2  El punto'),
  ],
  'K': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Vertical'),
    TraceStepDef(_build((p) => p..moveTo(0.75, 0.15)..lineTo(0.25, 0.50)), '2  Diagonal baja'),
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.50)..lineTo(0.75, 0.85)), '3  Diagonal alta'),
  ],
  'k': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Vertical'),
    TraceStepDef(_build((p) => p..moveTo(0.65, 0.45)..lineTo(0.25, 0.65)), '2  Baja hacia el centro'),
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.65)..lineTo(0.65, 0.85)), '3  Baja hacia afuera'),
  ],
  'L': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.3, 0.85)), '1  Vertical baja'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.85)..lineTo(0.75, 0.85)), '2  Derecha'),
  ],
  'l': [
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.15)..lineTo(0.5, 0.85)), '1  Vertical larga'),
  ],
  'M': [
    TraceStepDef(_build((p) => p..moveTo(0.15, 0.85)..lineTo(0.15, 0.15)), '1  Sube izquierda'),
    TraceStepDef(_build((p) => p..moveTo(0.15, 0.15)..lineTo(0.5, 0.50)), '2  Diagonal derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.50)..lineTo(0.85, 0.15)), '3  Sube derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.85, 0.15)..lineTo(0.85, 0.85)), '4  Baja derecha'),
  ],
  'm': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.45)..lineTo(0.2, 0.85)), '1  Vertical'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.2, 0.55)
      ..arcToPoint(const Offset(0.5, 0.55), radius: const Radius.circular(0.2), clockwise: true)
      ..lineTo(0.5, 0.85)), '2  Primera montañita'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.5, 0.55)
      ..arcToPoint(const Offset(0.8, 0.55), radius: const Radius.circular(0.2), clockwise: true)
      ..lineTo(0.8, 0.85)), '3  Segunda montañita'),
  ],
  'N': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.85)..lineTo(0.25, 0.15)), '1  Sube izquierda'),
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.75, 0.85)), '2  Diagonal derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.75, 0.85)..lineTo(0.75, 0.15)), '3  Sube derecha'),
  ],
  'n': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.45)..lineTo(0.3, 0.85)), '1  Vertical baja'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.3, 0.55)
      ..arcToPoint(const Offset(0.7, 0.55), radius: const Radius.circular(0.2), clockwise: true)
      ..lineTo(0.7, 0.85)), '2  Curva a la derecha'),
  ],
  'Ñ': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.85)..lineTo(0.25, 0.25)), '1  Sube izquierda'),
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.25)..lineTo(0.75, 0.85)), '2  Diagonal derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.75, 0.85)..lineTo(0.75, 0.25)), '3  Sube derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.12)..cubicTo(0.40, 0.02, 0.60, 0.22, 0.75, 0.12)), '4  ¡La virguniña!'),
  ],
  'ñ': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.45)..lineTo(0.3, 0.85)), '1  Vertical'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.3, 0.55)
      ..arcToPoint(const Offset(0.7, 0.55), radius: const Radius.circular(0.2), clockwise: true)
      ..lineTo(0.7, 0.85)), '2  Curva a la derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.30, 0.25)..cubicTo(0.45, 0.15, 0.55, 0.35, 0.70, 0.25)), '3  ¡La virguniña!'),
  ],
  'O': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.5, 0.15)
      ..arcToPoint(const Offset(0.5, 0.85), radius: const Radius.circular(0.35), clockwise: false)
      ..arcToPoint(const Offset(0.5, 0.15), radius: const Radius.circular(0.35), clockwise: false)), '1  Círculo grande'),
  ],
  'o': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.5, 0.35)
      ..arcToPoint(const Offset(0.5, 0.80), radius: const Radius.circular(0.25), clockwise: false)
      ..arcToPoint(const Offset(0.5, 0.35), radius: const Radius.circular(0.25), clockwise: false)), '1  Círculo pequeño'),
  ],
  'P': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.15)..lineTo(0.3, 0.85)), '1  Vertical'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.3, 0.15)
      ..arcToPoint(const Offset(0.3, 0.55), radius: const Radius.circular(0.3), clockwise: true)), '2  Círculo derecho'),
  ],
  'p': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.4)..lineTo(0.3, 0.95)), '1  Vertical profundo'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.3, 0.45)
      ..arcToPoint(const Offset(0.3, 0.75), radius: const Radius.circular(0.25), clockwise: true)), '2  Círculo derecho'),
  ],
  'Q': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.5, 0.15)
      ..arcToPoint(const Offset(0.5, 0.85), radius: const Radius.circular(0.35), clockwise: false)
      ..arcToPoint(const Offset(0.5, 0.15), radius: const Radius.circular(0.35), clockwise: false)), '1  Círculo grande'),
    TraceStepDef(_build((p) => p..moveTo(0.65, 0.65)..lineTo(0.85, 0.90)), '2  Diagonal baja'),
  ],
  'q': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.7, 0.45)
      ..arcToPoint(const Offset(0.7, 0.75), radius: const Radius.circular(0.25), clockwise: false)), '1  Círculo izquierdo'),
    TraceStepDef(_build((p) => p..moveTo(0.7, 0.4)..lineTo(0.7, 0.95)), '2  Vertical profundo'),
  ],
  'R': [
    TraceStepDef(_build((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Vertical baja'),
    TraceStepDef(_build((p) => p
      ..moveTo(0.25, 0.15)
      ..arcToPoint(const Offset(0.25, 0.55), radius: const Radius.circular(0.25), clockwise: true)), '2  Semiarco superior'),
    TraceStepDef(_build((p) => p..moveTo(0.40, 0.55)..lineTo(0.75, 0.85)), '3  Pata derecha'),
  ],
  'r': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.45)..lineTo(0.3, 0.85)), '1  Baja recto'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.55)..arcToPoint(const Offset(0.7, 0.45), radius: const Radius.circular(0.2), clockwise: true)), '2  Sube en arco'),
  ],
  'S': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.7, 0.25)
      ..arcToPoint(const Offset(0.5, 0.50), radius: const Radius.circular(0.2), clockwise: false)
      ..arcToPoint(const Offset(0.3, 0.75), radius: const Radius.circular(0.2), clockwise: true)), '1  Víbora completa'),
  ],
  's': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.7, 0.45)
      ..arcToPoint(const Offset(0.5, 0.65), radius: const Radius.circular(0.15), clockwise: false)
      ..arcToPoint(const Offset(0.3, 0.85), radius: const Radius.circular(0.15), clockwise: true)), '1  Víbora pequeña'),
  ],
  'T': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.15)..lineTo(0.8, 0.15)), '1  Techo arriba'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.15)..lineTo(0.5, 0.85)), '2  Vertical al medio'),
  ],
  't': [
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.25)..lineTo(0.5, 0.85)..arcToPoint(const Offset(0.7, 0.85), radius: const Radius.circular(0.1), clockwise: false)), '1  Baja y gancho'),
    TraceStepDef(_build((p) => p..moveTo(0.35, 0.45)..lineTo(0.65, 0.45)), '2  Cruce central'),
  ],
  'U': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.25, 0.15)
      ..lineTo(0.25, 0.60)
      ..arcToPoint(const Offset(0.75, 0.60), radius: const Radius.circular(0.25), clockwise: false)
      ..lineTo(0.75, 0.15)), '1  Baja, da vuelta y sube'),
  ],
  'u': [
    TraceStepDef(_build((p) => p
      ..moveTo(0.25, 0.45)
      ..lineTo(0.25, 0.75)
      ..arcToPoint(const Offset(0.75, 0.75), radius: const Radius.circular(0.2), clockwise: false)), '1  Baja y gira'),
    TraceStepDef(_build((p) => p..moveTo(0.75, 0.45)..lineTo(0.75, 0.85)), '2  Baja'),
  ],
  'V': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.15)..lineTo(0.5, 0.85)), '1  Baja a la derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.85)..lineTo(0.8, 0.15)), '2  Sube a la derecha'),
  ],
  'v': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.45)..lineTo(0.5, 0.85)), '1  Baja derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.85)..lineTo(0.7, 0.45)), '2  Sube derecha'),
  ],
  'W': [
    TraceStepDef(_build((p) => p..moveTo(0.15, 0.15)..lineTo(0.35, 0.85)), '1  Baja 1'),
    TraceStepDef(_build((p) => p..moveTo(0.35, 0.85)..lineTo(0.5, 0.40)), '2  Sube 1'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.40)..lineTo(0.65, 0.85)), '3  Baja 2'),
    TraceStepDef(_build((p) => p..moveTo(0.65, 0.85)..lineTo(0.85, 0.15)), '4  Sube 2'),
  ],
  'w': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.45)..lineTo(0.4, 0.85)), '1  Baja 1'),
    TraceStepDef(_build((p) => p..moveTo(0.4, 0.85)..lineTo(0.5, 0.60)), '2  Sube 1'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.60)..lineTo(0.6, 0.85)), '3  Baja 2'),
    TraceStepDef(_build((p) => p..moveTo(0.6, 0.85)..lineTo(0.8, 0.45)), '4  Sube 2'),
  ],
  'X': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.15)..lineTo(0.8, 0.85)), '1  Cruce a la derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.8, 0.15)..lineTo(0.2, 0.85)), '2  Cruce a la izquierda'),
  ],
  'x': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.45)..lineTo(0.7, 0.85)), '1  Cruce a la derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.7, 0.45)..lineTo(0.3, 0.85)), '2  Cruce a la izquierda'),
  ],
  'Y': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.15)..lineTo(0.5, 0.50)), '1  Diagonal izquierda'),
    TraceStepDef(_build((p) => p..moveTo(0.8, 0.15)..lineTo(0.5, 0.50)), '2  Diagonal derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.5, 0.50)..lineTo(0.5, 0.85)), '3  Tronco vertical'),
  ],
  'y': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.45)..lineTo(0.5, 0.75)), '1  Diagonal corta'),
    TraceStepDef(_build((p) => p..moveTo(0.8, 0.45)..lineTo(0.3, 0.95)), '2  Diagonal larga abajo'),
  ],
  'Z': [
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.15)..lineTo(0.8, 0.15)), '1  Derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.8, 0.15)..lineTo(0.2, 0.85)), '2  Diagonal bajando!'),
    TraceStepDef(_build((p) => p..moveTo(0.2, 0.85)..lineTo(0.8, 0.85)), '3  Derecha abajo'),
  ],
  'z': [
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.45)..lineTo(0.7, 0.45)), '1  Derecha'),
    TraceStepDef(_build((p) => p..moveTo(0.7, 0.45)..lineTo(0.3, 0.85)), '2  Diagonal bajando'),
    TraceStepDef(_build((p) => p..moveTo(0.3, 0.85)..lineTo(0.7, 0.85)), '3  Derecha abajo'),
  ],
};
