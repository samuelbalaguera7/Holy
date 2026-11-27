import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../models/enums.dart';
import 'repository_providers.dart';

/// Peticiones de un estado (pendientes o respondidas). Se actualiza sola
/// al crear, editar o cambiar el estado de una petición.
final prayersProvider = StreamProvider.autoDispose
    .family<List<PrayerRequest>, PrayerStatus>((ref, status) {
  return ref.watch(prayerRepositoryProvider).watchPrayers(status);
});
