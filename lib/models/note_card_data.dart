import '../data/database/app_database.dart';
import 'bible_reference.dart';

/// Lo que muestra una tarjeta de nota: la nota y sus referencias.
class NoteCardData {
  const NoteCardData({required this.note, required this.references});

  final Note note;
  final List<BibleReference> references;
}
