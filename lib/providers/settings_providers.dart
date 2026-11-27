import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_fonts.dart';
import '../theme/app_styles.dart';
import '../theme/app_theme.dart';

/// Preferencias del teléfono. Se cargan UNA vez en main() (antes de
/// mostrar la app) y aquí se entregan ya listas, sin esperas.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Se configura en main()'),
);

/// Claves de preferencias, en un solo lugar para evitar errores de tipeo.
abstract final class PrefKeys {
  static const legacyThemeMode = 'theme_mode'; // versión anterior
  static const style = 'app_style';
  static const uiFont = 'ui_font';
  static const readingFont = 'reading_font';
  static const fontSize = 'reading_font_size';
  static const lineHeight = 'reading_line_height';
  static const focusMode = 'focus_mode';
  static const customBackground = 'custom_bg';
  static const customAccent = 'custom_accent';
  static const customBlur = 'custom_blur';
  static const noteSort = 'note_sort';
  static const lastBook = 'last_book';
  static const lastChapter = 'last_chapter';
}

/// Apariencia elegida por el usuario.
@immutable
class AppearanceSettings {
  const AppearanceSettings({
    this.styleId = AppStyles.auto,
    this.uiFont = AppFonts.system,
    this.readingFont = 'lora',
    this.fontSize = 18,
    this.lineHeight = 1.6,
    this.focusMode = true,
    this.customBackground = 0xFF2A1B12,
    this.customAccent = 0xFFF2A93B,
    this.customBlur = 0.6,
  });

  final String styleId;
  final String uiFont;
  final String readingFont;
  final double fontSize;
  final double lineHeight;

  /// Ocultar las barras al desplazarse en la lectura.
  final bool focusMode;

  /// Colores del estilo personalizado (ARGB) y su difuminado (0 a 1).
  final int customBackground;
  final int customAccent;
  final double customBlur;

  AppStyle get customStyle => AppStyles.custom(
        background: Color(customBackground),
        accent: Color(customAccent),
        blur: customBlur,
      );

  AppearanceSettings copyWith({
    String? styleId,
    String? uiFont,
    String? readingFont,
    double? fontSize,
    double? lineHeight,
    bool? focusMode,
    int? customBackground,
    int? customAccent,
    double? customBlur,
  }) =>
      AppearanceSettings(
        styleId: styleId ?? this.styleId,
        uiFont: uiFont ?? this.uiFont,
        readingFont: readingFont ?? this.readingFont,
        fontSize: fontSize ?? this.fontSize,
        lineHeight: lineHeight ?? this.lineHeight,
        focusMode: focusMode ?? this.focusMode,
        customBackground: customBackground ?? this.customBackground,
        customAccent: customAccent ?? this.customAccent,
        customBlur: customBlur ?? this.customBlur,
      );

  /// Lee la configuración guardada (también la usa main() para precargar
  /// las tipografías antes del primer cuadro).
  static AppearanceSettings fromPrefs(SharedPreferences prefs) {
    // Migración desde la versión con Claro/Oscuro/Sistema.
    final legacy = switch (prefs.getString(PrefKeys.legacyThemeMode)) {
      'dark' => AppStyles.holy.id,
      'light' => AppStyles.crema.id,
      _ => AppStyles.auto,
    };
    return AppearanceSettings(
      styleId: prefs.getString(PrefKeys.style) ?? legacy,
      uiFont: prefs.getString(PrefKeys.uiFont) ?? AppFonts.system,
      readingFont: prefs.getString(PrefKeys.readingFont) ?? 'lora',
      fontSize: prefs.getDouble(PrefKeys.fontSize) ?? 18,
      lineHeight: prefs.getDouble(PrefKeys.lineHeight) ?? 1.6,
      focusMode: prefs.getBool(PrefKeys.focusMode) ?? true,
      customBackground: prefs.getInt(PrefKeys.customBackground) ?? 0xFF2A1B12,
      customAccent: prefs.getInt(PrefKeys.customAccent) ?? 0xFFF2A93B,
      customBlur: prefs.getDouble(PrefKeys.customBlur) ?? 0.6,
    );
  }
}

class AppearanceNotifier extends Notifier<AppearanceSettings> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppearanceSettings build() =>
      AppearanceSettings.fromPrefs(ref.watch(sharedPreferencesProvider));

  void setStyle(String id) {
    state = state.copyWith(styleId: id);
    _prefs.setString(PrefKeys.style, id);
  }

  /// Carga la tipografía ANTES de aplicarla, para que no haya un salto
  /// visual con la tipografía equivocada.
  Future<void> setUiFont(String id) async {
    await AppFonts.ensureLoaded(id);
    state = state.copyWith(uiFont: id);
    await _prefs.setString(PrefKeys.uiFont, id);
  }

  Future<void> setReadingFont(String id) async {
    await AppFonts.ensureLoaded(id);
    state = state.copyWith(readingFont: id);
    await _prefs.setString(PrefKeys.readingFont, id);
  }

  /// Guarda y activa el estilo personalizado.
  void setCustomStyle({
    required Color background,
    required Color accent,
    required double blur,
  }) {
    state = state.copyWith(
      styleId: AppStyles.customId,
      customBackground: background.toARGB32(),
      customAccent: accent.toARGB32(),
      customBlur: blur,
    );
    _prefs
      ..setString(PrefKeys.style, AppStyles.customId)
      ..setInt(PrefKeys.customBackground, background.toARGB32())
      ..setInt(PrefKeys.customAccent, accent.toARGB32())
      ..setDouble(PrefKeys.customBlur, blur);
  }

  void setFocusMode(bool value) {
    state = state.copyWith(focusMode: value);
    _prefs.setBool(PrefKeys.focusMode, value);
  }

  void setReading({required double fontSize, required double lineHeight}) {
    state = state.copyWith(fontSize: fontSize, lineHeight: lineHeight);
    _prefs
      ..setDouble(PrefKeys.fontSize, fontSize)
      ..setDouble(PrefKeys.lineHeight, lineHeight);
  }
}

final appearanceProvider =
    NotifierProvider<AppearanceNotifier, AppearanceSettings>(
        AppearanceNotifier.new);

/// Temas listos para MaterialApp. Riverpod los guarda en memoria y solo los
/// reconstruye cuando cambia la apariencia, no en cada redibujado.
typedef AppThemes = ({ThemeData light, ThemeData dark, ThemeMode mode});

final appThemeProvider = Provider<AppThemes>((ref) {
  final s = ref.watch(appearanceProvider);
  final reading = ReadingStyle(
    fontFamily: AppFonts.familyOf(s.readingFont),
    fontSize: s.fontSize,
    lineHeight: s.lineHeight,
  );
  final uiFamily = AppFonts.familyOf(s.uiFont);
  ThemeData build(AppStyle style) =>
      AppTheme.build(style, uiFontFamily: uiFamily, reading: reading);

  if (s.styleId == AppStyles.auto) {
    return (
      light: build(AppStyles.crema),
      dark: build(AppStyles.holy),
      mode: ThemeMode.system,
    );
  }
  final style = s.styleId == AppStyles.customId
      ? s.customStyle
      : AppStyles.byId(s.styleId);
  final theme = build(style);
  return (
    light: theme,
    dark: theme,
    mode: style.brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
  );
});
