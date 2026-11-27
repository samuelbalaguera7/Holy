import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/backup/backup_destination.dart';
import '../services/backup/backup_service.dart';
import '../services/backup/local_file_destination.dart';
import 'database_providers.dart';
import 'settings_providers.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);

/// Destino activo. Para respaldar en la nube en el futuro, basta con
/// devolver aquí otra implementación de BackupDestination.
final backupDestinationProvider =
    Provider<BackupDestination>((ref) => LocalFileDestination());

/// Fecha del último respaldo exportado (se muestra en Ajustes).
class LastBackupNotifier extends Notifier<DateTime?> {
  static const _key = 'last_backup_at';

  @override
  DateTime? build() {
    final millis = ref.watch(sharedPreferencesProvider).getInt(_key);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  void markNow() {
    final now = DateTime.now();
    state = now;
    ref.read(sharedPreferencesProvider).setInt(_key, now.millisecondsSinceEpoch);
  }
}

final lastBackupProvider =
    NotifierProvider<LastBackupNotifier, DateTime?>(LastBackupNotifier.new);
