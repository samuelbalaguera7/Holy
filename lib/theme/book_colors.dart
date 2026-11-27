import 'package:flutter/material.dart';

/// Color de la línea de cada tarjeta, según el grupo del libro.
/// 10 grupos (y no 66 colores) para que se distingan a simple vista.
Color bookGroupColor(int bookId) => switch (bookId) {
      <= 5 => const Color(0xFFC0843D), // Ley
      <= 17 => const Color(0xFF8C6A4F), // Historia
      <= 22 => const Color(0xFFB85C7A), // Poesía
      <= 27 => const Color(0xFF7B5EA7), // Profetas mayores
      <= 39 => const Color(0xFF5B7FB0), // Profetas menores
      <= 43 => const Color(0xFFC9A227), // Evangelios
      44 => const Color(0xFFD2733A), // Hechos
      <= 57 => const Color(0xFF4F9A7A), // Cartas de Pablo
      <= 65 => const Color(0xFF3F8E9E), // Cartas generales
      _ => const Color(0xFFB5473A), // Apocalipsis
    };
