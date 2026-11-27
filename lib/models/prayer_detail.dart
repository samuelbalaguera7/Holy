import '../data/database/app_database.dart';
import 'bible_reference.dart';

/// Una petición de oración con sus referencias bíblicas.
class PrayerDetail {
  const PrayerDetail({required this.request, required this.references});

  final PrayerRequest request;
  final List<BibleReference> references;
}
