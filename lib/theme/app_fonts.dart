import 'package:flutter/services.dart';

/// Una tipografía que se puede elegir en Ajustes.
class FontOption {
  const FontOption(this.id, this.label, this.family);

  final String id;
  final String label;

  /// null = la tipografía del sistema (Roboto en Android).
  final String? family;
}

/// Tipografías incluidas en la app (licencia OFL de Google Fonts).
///
/// RENDIMIENTO: no se registran todas al arrancar. Cada una se carga solo
/// cuando se usa (unos 45 KB cada una), así el arranque no se vuelve lento.
abstract final class AppFonts {
  static const system = 'system';

  static const ui = <FontOption>[
    FontOption(system, 'Sistema', null),
    FontOption('nunito', 'Nunito', 'Nunito'),
    FontOption('poppins', 'Poppins', 'Poppins'),
  ];

  static const reading = <FontOption>[
    FontOption(system, 'Igual que la app', null),
    FontOption('lora', 'Lora', 'Lora'),
    FontOption('literata', 'Literata', 'Literata'),
    FontOption('ebgaramond', 'EB Garamond', 'EBGaramond'),
  ];

  static final _loaded = <String>{};

  static String? familyOf(String id) {
    for (final option in [...ui, ...reading]) {
      if (option.id == id) return option.family;
    }
    return null;
  }

  /// Registra la tipografía (normal y negrita) si aún no está cargada.
  static Future<void> ensureLoaded(String id) async {
    final family = familyOf(id);
    if (family == null || _loaded.contains(id)) return;
    final loader = FontLoader(family)
      ..addFont(rootBundle.load('assets/data/font_${id}_400.ttf'))
      ..addFont(rootBundle.load('assets/data/font_${id}_700.ttf'));
    await loader.load();
    _loaded.add(id);
  }
}
