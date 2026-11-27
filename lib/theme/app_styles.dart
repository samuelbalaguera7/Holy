import 'package:flutter/material.dart';

/// Un estilo visual completo: fondo con degradado, superficies, texto y acento.
///
/// Todos los colores de la app salen de aquí, así que agregar un estilo nuevo
/// es solo agregar una entrada a [AppStyles.all].
@immutable
class AppStyle {
  const AppStyle({
    required this.id,
    required this.name,
    required this.brightness,
    required this.backgroundCenter,
    required this.backgroundEdge,
    required this.surface,
    required this.text,
    required this.accent,
  });

  final String id;
  final String name;
  final Brightness brightness;

  /// Fondo: degradado radial, más claro al centro y más oscuro en los bordes
  /// (como el resplandor del logo).
  final Color backgroundCenter;
  final Color backgroundEdge;

  /// Tarjetas, menú lateral, paneles y barra inferior.
  final Color surface;
  final Color text;
  final Color accent;
}

abstract final class AppStyles {
  /// Valor especial: Crema de día y Holy de noche, según el teléfono.
  static const auto = 'auto';

  static const holy = AppStyle(
    id: 'holy',
    name: 'Holy',
    brightness: Brightness.dark,
    backgroundCenter: Color(0xFF3B2416),
    backgroundEdge: Color(0xFF120A06),
    surface: Color(0xFF22160E),
    text: Color(0xFFF5E9DA),
    accent: Color(0xFFF2A93B),
  );

  static const crema = AppStyle(
    id: 'crema',
    name: 'Crema',
    brightness: Brightness.light,
    backgroundCenter: Color(0xFFFFFBF4),
    backgroundEdge: Color(0xFFF0E2CC),
    surface: Color(0xFFFFF8EE),
    text: Color(0xFF2B1D12),
    accent: Color(0xFF9A5B1E),
  );

  static const all = <AppStyle>[
    holy,
    crema,
    AppStyle(
      id: 'sepia',
      name: 'Sepia',
      brightness: Brightness.light,
      backgroundCenter: Color(0xFFF7EEDB),
      backgroundEdge: Color(0xFFE6D7B8),
      surface: Color(0xFFF6EBD4),
      text: Color(0xFF4A3828),
      accent: Color(0xFF8E5B2A),
    ),
    AppStyle(
      id: 'champagne',
      name: 'Champagne',
      brightness: Brightness.light,
      backgroundCenter: Color(0xFFFCFAF6),
      backgroundEdge: Color(0xFFEDE4D5),
      surface: Color(0xFFFFFDF9),
      text: Color(0xFF262220),
      accent: Color(0xFFA8824A),
    ),
    AppStyle(
      id: 'terracota',
      name: 'Terracota',
      brightness: Brightness.light,
      backgroundCenter: Color(0xFFFBF3EB),
      backgroundEdge: Color(0xFFEDD9C6),
      surface: Color(0xFFFCF6F0),
      text: Color(0xFF3A241C),
      accent: Color(0xFFB4553A),
    ),
    AppStyle(
      id: 'salvia',
      name: 'Salvia',
      brightness: Brightness.light,
      backgroundCenter: Color(0xFFF5F7F2),
      backgroundEdge: Color(0xFFDFE6D9),
      surface: Color(0xFFF9FBF7),
      text: Color(0xFF24302A),
      accent: Color(0xFF5F7F66),
    ),
    AppStyle(
      id: 'esmeralda',
      name: 'Esmeralda',
      brightness: Brightness.dark,
      backgroundCenter: Color(0xFF17382F),
      backgroundEdge: Color(0xFF06120E),
      surface: Color(0xFF0F2520),
      text: Color(0xFFEDE6D6),
      accent: Color(0xFFD9B76A),
    ),
    AppStyle(
      id: 'borgona',
      name: 'Borgoña',
      brightness: Brightness.dark,
      backgroundCenter: Color(0xFF431824),
      backgroundEdge: Color(0xFF13050A),
      surface: Color(0xFF2A0F18),
      text: Color(0xFFF4E4E2),
      accent: Color(0xFFE7A9A0),
    ),
    AppStyle(
      id: 'noche',
      name: 'Noche',
      brightness: Brightness.dark,
      backgroundCenter: Color(0xFF1B1B1E),
      backgroundEdge: Color(0xFF000000),
      surface: Color(0xFF141416),
      text: Color(0xFFECE7E1),
      accent: Color(0xFFE8B465),
    ),
  ];

  /// Estilo creado por el usuario en "Colores personalizados".
  static const customId = 'custom';

  /// Arma un estilo completo a partir de 2 colores y el difuminado (0 a 1).
  /// El color del texto se elige solo para que siempre se lea bien.
  static AppStyle custom({
    required Color background,
    required Color accent,
    required double blur,
  }) {
    final dark = background.computeLuminance() < 0.35;
    return AppStyle(
      id: customId,
      name: 'Personalizado',
      brightness: dark ? Brightness.dark : Brightness.light,
      // Difuminado: centro más claro y bordes más oscuros, según [blur].
      backgroundCenter:
          Color.lerp(background, Colors.white, blur * (dark ? 0.14 : 0.55))!,
      backgroundEdge:
          Color.lerp(background, Colors.black, blur * (dark ? 0.6 : 0.12))!,
      surface: Color.lerp(background, Colors.white, dark ? 0.06 : 0.6)!,
      text: dark ? const Color(0xFFF5EDE3) : const Color(0xFF221A14),
      accent: accent,
    );
  }

  static AppStyle byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => holy);
}
