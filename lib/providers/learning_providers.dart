import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import 'repository_providers.dart';

/// Lo aprendido un día (el parámetro es el día a medianoche).
final dayLearningProvider =
    StreamProvider.autoDispose.family<Learning?, DateTime>((ref, day) {
  return ref.watch(learningRepositoryProvider).watchDay(day);
});

/// Días del mes con algo aprendido (el parámetro es el día 1 del mes).
final monthLearningDaysProvider =
    StreamProvider.autoDispose.family<Set<int>, DateTime>((ref, month) {
  return ref
      .watch(learningRepositoryProvider)
      .watchBetween(
        DateTime(month.year, month.month),
        DateTime(month.year, month.month + 1),
      )
      .map((list) => {for (final l in list) l.day.toLocal().day});
});
