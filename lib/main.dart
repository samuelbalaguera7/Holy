import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/settings_providers.dart';
import 'screens/home_shell.dart';
import 'screens/startup_gate.dart';
import 'theme/app_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Solo se cargan las dos tipografías elegidas (unos 90 KB), en paralelo,
  // antes del primer cuadro: la app abre ya con la letra correcta.
  final appearance = AppearanceSettings.fromPrefs(prefs);
  await Future.wait([
    AppFonts.ensureLoaded(appearance.uiFont),
    AppFonts.ensureLoaded(appearance.readingFont),
  ]);

  runApp(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: const HolyApp(),
  ));
}

class HolyApp extends ConsumerWidget {
  const HolyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themes = ref.watch(appThemeProvider);
    return MaterialApp(
      title: 'Holy',
      debugShowCheckedModeBanner: false,
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: themes.mode,
      // Textos del sistema en español: calendario, copiar/pegar, botones.
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const StartupGate(child: HomeShell()),
    );
  }
}
