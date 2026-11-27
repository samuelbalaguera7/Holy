import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import 'repository_providers.dart';

/// Todos los ayunos (lista y calendario).
final fastsProvider = StreamProvider.autoDispose<List<Fast>>(
  (ref) => ref.watch(fastRepositoryProvider).watchFasts(),
);

/// Un ayuno (pantalla de detalle).
final fastProvider = StreamProvider.autoDispose.family<Fast?, int>(
  (ref, id) => ref.watch(fastRepositoryProvider).watchFast(id),
);
