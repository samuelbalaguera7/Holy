import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../services/reminder_service.dart';
import 'repository_providers.dart';
import 'settings_providers.dart';

/// Servicio de recordatorios (una sola instancia).
final reminderServiceProvider = Provider<ReminderService>(
  (ref) => ReminderService(ref.watch(sharedPreferencesProvider)),
);

/// Compromisos de un mes (el parámetro es el día 1 del mes).
final monthCommitmentsProvider = StreamProvider.autoDispose
    .family<List<Commitment>, DateTime>((ref, month) {
  return ref.watch(commitmentRepositoryProvider).watchBetween(
        DateTime(month.year, month.month),
        DateTime(month.year, month.month + 1),
      );
});

/// Próximos compromisos pendientes (Inicio).
final upcomingCommitmentsProvider = StreamProvider.autoDispose<List<Commitment>>(
  (ref) => ref.watch(commitmentRepositoryProvider).watchUpcoming(),
);
