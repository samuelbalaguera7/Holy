import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/repository_providers.dart';
import '../markdown/markdown_editing_controller.dart';
import 'reference_picker_dialog.dart';

/// Pega en la nota el texto completo de un pasaje, como cita:
///
///   > **Juan 3:16-17**
///   > 16 Porque de tal manera amó Dios… 17 Porque no envió Dios…
///
/// Al abrir el diálogo el teclado se cierra y la barra de formato
/// desaparece; por eso todo lo necesario se toma ANTES de abrirlo.
Future<void> quoteVerseInto(
  BuildContext context,
  WidgetRef ref,
  MarkdownEditingController controller,
) async {
  final books = switch (ref.read(booksProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (books == null) return;
  final repo = ref.read(bibleRepositoryProvider);
  final navigatorContext = Navigator.of(context).context;
  final messenger = ScaffoldMessenger.of(context);
  final position = controller.selection.isValid
      ? controller.selection.baseOffset
      : controller.text.length;

  final reference =
      await showReferencePicker(navigatorContext, books: books, defaultBookId: 43);
  if (reference == null) return;

  final chapter = reference.chapter;
  final start = reference.verseStart;
  if (chapter == null || start == null) {
    messenger.showSnackBar(const SnackBar(
        content: Text('Elige el capítulo y el versículo que quieres citar.')));
    return;
  }
  final end = reference.verseEnd ?? start;
  // RENDIMIENTO: una sola consulta (el capítulo, que usa el índice).
  final verses = (await repo.getChapter(reference.bookId, chapter))
      .where((v) => v.verse >= start && v.verse <= end)
      .toList();
  if (verses.isEmpty) return;

  final label = reference.format(books[reference.bookId]!.name);
  final text = verses.length == 1
      ? verses.first.content
      : verses.map((v) => '${v.verse} ${v.content}').join(' ');
  controller.insertBlock('> **$label**\n> $text', at: position);
}
