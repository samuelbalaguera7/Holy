import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/bible_reference.dart';
import '../../providers/repository_providers.dart';
import '../../screens/bible/bible_home_screen.dart';
import 'reference_picker_dialog.dart';

/// Referencias de una nota en modo edición: tocar una la edita,
/// la "x" la quita y el último chip agrega una nueva.
class ReferencesEditor extends ConsumerWidget {
  const ReferencesEditor({
    super.key,
    required this.references,
    required this.onChanged,
    required this.defaultBookId,
  });

  final List<BibleReference> references;
  final ValueChanged<List<BibleReference>> onChanged;

  /// Libro que aparece preseleccionado al agregar (el de la sección).
  final int defaultBookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider);
    return books.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => Text('No se pudieron cargar los libros: $e'),
      data: (bookMap) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final (index, reference) in references.indexed)
            InputChip(
              avatar: const Icon(Icons.bookmark_outline, size: 18),
              label: Text(_label(bookMap, reference)),
              // Tocar la etiqueta: ir al versículo o editar la referencia.
              onPressed: () => _actions(context, bookMap, index),
              onDeleted: () => onChanged([...references]..removeAt(index)),
            ),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('Referencia'),
            onPressed: () => _add(context, bookMap),
          ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, Map<int, Book> books) async {
    final result = await showReferencePicker(
      context,
      books: books,
      defaultBookId: defaultBookId,
    );
    if (result == null || references.contains(result)) return;
    onChanged([...references, result]);
  }

  Future<void> _actions(
      BuildContext context, Map<int, Book> books, int index) async {
    final reference = references[index];
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text('Ir a ${_label(books, reference)}'),
              onTap: () => Navigator.pop(context, 'open'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar referencia'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'open') {
      openChapter(context, reference.bookId, reference.chapter ?? 1,
          verse: reference.verseStart);
    } else if (action == 'edit') {
      await _edit(context, books, index);
    }
  }

  Future<void> _edit(
      BuildContext context, Map<int, Book> books, int index) async {
    final result = await showReferencePicker(
      context,
      books: books,
      defaultBookId: defaultBookId,
      initial: references[index],
    );
    if (result == null) return;
    onChanged([...references]..[index] = result);
  }
}

/// Referencias en modo lectura. Tocar una abre la Biblia en ese pasaje.
class ReferenceChips extends ConsumerWidget {
  const ReferenceChips({super.key, required this.references, this.onTap});

  final List<BibleReference> references;
  final ValueChanged<BibleReference>? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider);
    return books.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (bookMap) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final reference in references)
            ActionChip(
              avatar: const Icon(Icons.bookmark_outline, size: 18),
              label: Text(_label(bookMap, reference)),
              onPressed: onTap == null ? null : () => onTap!(reference),
            ),
        ],
      ),
    );
  }
}

String _label(Map<int, Book> books, BibleReference reference) =>
    reference.format(books[reference.bookId]?.name ?? 'Libro ${reference.bookId}');
