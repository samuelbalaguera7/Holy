import '../data/database/app_database.dart';
import 'bible_reference.dart';

/// Una nota con todas sus referencias bíblicas.
///
/// [note] es la fila generada por Drift (tabla notes); las referencias se
/// convierten a [BibleReference] para que la interfaz no dependa de la
/// estructura de la tabla note_references.
class NoteDetail {
  const NoteDetail({required this.note, required this.references});

  final Note note;
  final List<BibleReference> references;
}
