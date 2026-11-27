import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../services/content_import_service.dart';

/// Una sola instancia de la base de datos para toda la app.
/// Cualquier repositorio la obtiene con `ref.watch(databaseProvider)`.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Importa el contenido fijo si hace falta. La pantalla de arranque
/// espera a que termine antes de mostrar la app.
final contentImportProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(databaseProvider);
  await ContentImportService(db).importIfNeeded();
});
