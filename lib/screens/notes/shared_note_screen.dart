import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/repository_providers.dart';
import '../../services/note_export_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/markdown/markdown_view.dart';
import '../../widgets/notes/reference_chips.dart';
import 'note_screen.dart';

/// Abre la vista previa de una nota recibida en un archivo .holy.
/// Si el texto no es una nota válida, avisa con un mensaje.
void openSharedNote(BuildContext context, String fileContent) {
  final note = NoteExportService.parseHolyFile(fileContent);
  if (note == null) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Ese archivo no es una nota de Holy.')));
    return;
  }
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => SharedNoteScreen(note: note),
  ));
}

/// Nota recibida: se ve igual que en la app de quien la envió (negritas,
/// resaltados, listas...) y se puede guardar en las notas propias.
class SharedNoteScreen extends ConsumerStatefulWidget {
  const SharedNoteScreen({super.key, required this.note});

  final HolyNoteFile note;

  @override
  ConsumerState<SharedNoteScreen> createState() => _SharedNoteScreenState();
}

class _SharedNoteScreenState extends ConsumerState<SharedNoteScreen> {
  bool _saving = false;

  /// Destino: la misma sección personalizada que tenía quien la envió;
  /// si venía de un libro, el libro de su primera referencia; si no, la
  /// sección "Compartidas".
  Future<void> _save() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final repo = ref.read(notesRepositoryProvider);
      final note = widget.note;
      final sectionName = note.sectionName;
      final int sectionId;
      if (sectionName != null) {
        sectionId = await repo.getOrCreateCustomSection(sectionName);
      } else if (note.references.isNotEmpty) {
        sectionId = await repo.getBookSectionId(note.references.first.bookId);
      } else {
        sectionId = await repo.getOrCreateCustomSection('Compartidas');
      }
      final id = await repo.saveNote(
        sectionId: sectionId,
        title: note.title,
        author: note.author,
        content: note.markdown,
        references: note.references,
      );
      if (!mounted) return;
      messenger.showSnackBar(
          const SnackBar(content: Text('Nota guardada en tus anotaciones')));
      navigator.pushReplacement(MaterialPageRoute(
        builder: (_) => NoteScreen(sectionId: sectionId, noteId: id),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo guardar: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = widget.note;
    final muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(title: const Text('Nota recibida')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saving ? null : _save,
        icon: _saving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.download_done),
        label: const Text('Guardar en mis notas'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          Text(
            note.title.isEmpty ? 'Devocional' : note.title,
            style: theme.textTheme.headlineSmall,
          ),
          if (note.author.isNotEmpty)
            Text(note.author,
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 6),
          Text(
            [
              'Escrita ${formatDate(note.createdAt)}',
              if (note.sectionName != null) note.sectionName!,
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          if (note.references.isNotEmpty) ...[
            const SizedBox(height: 12),
            ReferenceChips(references: note.references),
          ],
          const SizedBox(height: 20),
          SelectionArea(child: MarkdownView(note.markdown)),
        ],
      ),
    );
  }
}
