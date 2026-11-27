import 'package:flutter/material.dart';

import '../models/enums.dart';

/// Colores de resaltado.
///
/// La base guarda solo la CLAVE (yellow, green...); aquí se decide el
/// tono según el tema:
///   - Claro: pasteles suaves, el texto oscuro se lee sin esfuerzo.
///   - Oscuro: tonos profundos y apagados, el texto claro sigue legible
///     y no deslumbran de noche.
abstract final class HighlightPalette {
  static const _light = {
    HighlightColor.yellow: Color(0xFFFFF1A8),
    HighlightColor.green: Color(0xFFD3F2DC),
    HighlightColor.blue: Color(0xFFD5E8FF),
    HighlightColor.pink: Color(0xFFFFDCE7),
    HighlightColor.orange: Color(0xFFFFE2C2),
    HighlightColor.purple: Color(0xFFE7DCFF),
  };

  static const _dark = {
    HighlightColor.yellow: Color(0xFF5A5020),
    HighlightColor.green: Color(0xFF234E38),
    HighlightColor.blue: Color(0xFF1E3D63),
    HighlightColor.pink: Color(0xFF5B293E),
    HighlightColor.orange: Color(0xFF5B3D1E),
    HighlightColor.purple: Color(0xFF3C2E63),
  };

  /// Fondo del versículo resaltado para el tema actual.
  static Color background(HighlightColor color, Brightness brightness) =>
      (brightness == Brightness.dark ? _dark : _light)[color]!;

  static String label(HighlightColor color) => switch (color) {
        HighlightColor.yellow => 'Amarillo',
        HighlightColor.green => 'Verde',
        HighlightColor.blue => 'Azul',
        HighlightColor.pink => 'Rosa',
        HighlightColor.orange => 'Naranja',
        HighlightColor.purple => 'Morado',
      };
}
