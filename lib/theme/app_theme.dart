import 'package:flutter/material.dart';

import 'app_styles.dart';

/// Construye el ThemeData de Material 3 a partir de un [AppStyle].
abstract final class AppTheme {
  static ThemeData build(
    AppStyle style, {
    String? uiFontFamily,
    required ReadingStyle reading,
  }) {
    final scheme = _scheme(style);
    return ThemeData(
      colorScheme: scheme,
      fontFamily: uiFontFamily,
      // El fondo lo pinta el degradado (ver HolyPageTransitionsBuilder).
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: style.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: style.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: style.surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: style.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android:
            HolyPageTransitionsBuilder(ZoomPageTransitionsBuilder()),
        TargetPlatform.iOS:
            HolyPageTransitionsBuilder(ZoomPageTransitionsBuilder()),
      }),
      extensions: [
        HolyBackground(center: style.backgroundCenter, edge: style.backgroundEdge),
        reading,
      ],
    );
  }

  /// Esquema de colores: se parte del acento y se ajustan las superficies
  /// para que todo combine con el fondo del estilo.
  static ColorScheme _scheme(AppStyle s) {
    final base = ColorScheme.fromSeed(seedColor: s.accent, brightness: s.brightness);
    Color mix(double amount) =>
        Color.alphaBlend(s.text.withValues(alpha: amount), s.surface);
    Color tint(double amount) =>
        Color.alphaBlend(s.accent.withValues(alpha: amount), s.surface);
    Color on(Color c) =>
        c.computeLuminance() > 0.45 ? const Color(0xFF1A120C) : Colors.white;

    return base.copyWith(
      primary: s.accent,
      onPrimary: on(s.accent),
      primaryContainer: tint(0.22),
      onPrimaryContainer: s.text,
      secondaryContainer: tint(0.14),
      onSecondaryContainer: s.text,
      surface: s.surface,
      onSurface: s.text,
      onSurfaceVariant: mix(0.68),
      surfaceContainerLowest: s.surface,
      surfaceContainerLow: mix(0.03),
      surfaceContainer: mix(0.05),
      surfaceContainerHigh: mix(0.08),
      surfaceContainerHighest: mix(0.11),
      outline: mix(0.38),
      outlineVariant: mix(0.14),
    );
  }
}

/// Colores del fondo con degradado del estilo actual.
@immutable
class HolyBackground extends ThemeExtension<HolyBackground> {
  const HolyBackground({required this.center, required this.edge});

  final Color center;
  final Color edge;

  Gradient get gradient => RadialGradient(
        center: const Alignment(0, -0.3),
        radius: 1.2,
        colors: [center, edge],
      );

  @override
  HolyBackground copyWith({Color? center, Color? edge}) =>
      HolyBackground(center: center ?? this.center, edge: edge ?? this.edge);

  @override
  HolyBackground lerp(HolyBackground? other, double t) => other == null
      ? this
      : HolyBackground(
          center: Color.lerp(center, other.center, t)!,
          edge: Color.lerp(edge, other.edge, t)!,
        );
}

/// Preferencias de lectura (Biblia, notas, comentarios).
///
/// Vive en el tema: los textos la leen con ReadingStyle.of(context) sin
/// suscribirse cada uno a un provider, lo que mantiene las listas rápidas.
@immutable
class ReadingStyle extends ThemeExtension<ReadingStyle> {
  const ReadingStyle({
    this.fontFamily,
    this.fontSize = 18,
    this.lineHeight = 1.6,
  });

  final String? fontFamily;
  final double fontSize;
  final double lineHeight;

  static ReadingStyle of(BuildContext context) =>
      Theme.of(context).extension<ReadingStyle>() ?? const ReadingStyle();

  /// Aplica la tipografía, el tamaño ([scale] relativo) y el interlineado.
  TextStyle apply(TextStyle base, {double scale = 1}) => base.copyWith(
        fontFamily: fontFamily,
        fontSize: fontSize * scale,
        height: lineHeight,
      );

  @override
  ReadingStyle copyWith({String? fontFamily, double? fontSize, double? lineHeight}) =>
      ReadingStyle(
        fontFamily: fontFamily ?? this.fontFamily,
        fontSize: fontSize ?? this.fontSize,
        lineHeight: lineHeight ?? this.lineHeight,
      );

  @override
  ReadingStyle lerp(ReadingStyle? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// Envuelve cada pantalla con el fondo degradado.
///
/// RENDIMIENTO: el degradado se pinta una sola vez por pantalla; el
/// RepaintBoundary evita repintarlo cuando el contenido se desplaza.
class HolyPageTransitionsBuilder extends PageTransitionsBuilder {
  const HolyPageTransitionsBuilder(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions(
        route, context, animation, secondaryAnimation, HolyBackgroundBox(child: child));
  }
}

class HolyBackgroundBox extends StatelessWidget {
  const HolyBackgroundBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).extension<HolyBackground>();
    if (background == null) return child;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: background.gradient),
      child: RepaintBoundary(child: child),
    );
  }
}
