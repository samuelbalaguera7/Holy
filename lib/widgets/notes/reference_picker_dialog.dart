import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/bible_reference.dart';
import '../../providers/repository_providers.dart';

/// Abre el selector de referencia. Devuelve null si se cancela.
///
/// Todo se elige con listas desplegables (libro, capítulo, versículos):
/// así es imposible escribir una referencia que no existe, como Juan 3:99.
Future<BibleReference?> showReferencePicker(
  BuildContext context, {
  required Map<int, Book> books,
  required int defaultBookId,
  BibleReference? initial,
}) {
  return showDialog<BibleReference>(
    context: context,
    builder: (_) => _ReferencePickerDialog(
      books: books,
      defaultBookId: defaultBookId,
      initial: initial,
    ),
  );
}

class _ReferencePickerDialog extends ConsumerStatefulWidget {
  const _ReferencePickerDialog({
    required this.books,
    required this.defaultBookId,
    this.initial,
  });

  final Map<int, Book> books;
  final int defaultBookId;
  final BibleReference? initial;

  @override
  ConsumerState<_ReferencePickerDialog> createState() =>
      _ReferencePickerDialogState();
}

class _ReferencePickerDialogState
    extends ConsumerState<_ReferencePickerDialog> {
  late int _bookId;
  int? _chapter;
  int? _verseStart;
  int? _verseEnd;
  int? _verseCount; // versículos del capítulo elegido

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _bookId = initial?.bookId ?? widget.defaultBookId;
    _chapter = initial?.chapter;
    _verseStart = initial?.verseStart;
    _verseEnd = initial?.verseEnd;
    _loadVerseCount();
  }

  Future<void> _loadVerseCount() async {
    final chapter = _chapter;
    if (chapter == null) {
      // Sin setState: este método también se llama desde initState.
      _verseCount = null;
      return;
    }
    final count =
        await ref.read(bibleRepositoryProvider).verseCount(_bookId, chapter);
    // Si el usuario cambió de capítulo mientras cargaba, se ignora.
    if (!mounted || chapter != _chapter) return;
    setState(() => _verseCount = count);
  }

  BibleReference get _current => BibleReference(
        bookId: _bookId,
        chapter: _chapter,
        verseStart: _chapter == null ? null : _verseStart,
        verseEnd: _verseStart == null ? null : _verseEnd,
      );

  @override
  Widget build(BuildContext context) {
    final book = widget.books[_bookId]!;
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Referencia bíblica'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _dropdown<int>(
              label: 'Libro',
              value: _bookId,
              items: [
                for (final b in widget.books.values)
                  DropdownMenuItem(value: b.id, child: Text(b.name)),
              ],
              onChanged: (id) {
                if (id == null) return;
                setState(() {
                  _bookId = id;
                  _chapter = null;
                  _verseStart = null;
                  _verseEnd = null;
                });
                _loadVerseCount();
              },
            ),
            const SizedBox(height: 12),
            _dropdown<int?>(
              label: 'Capítulo',
              value: _chapter,
              items: [
                const DropdownMenuItem(value: null, child: Text('Todo el libro')),
                for (var c = 1; c <= book.chapterCount; c++)
                  DropdownMenuItem(value: c, child: Text('$c')),
              ],
              onChanged: (c) {
                setState(() {
                  _chapter = c;
                  _verseStart = null;
                  _verseEnd = null;
                  _verseCount = null;
                });
                _loadVerseCount();
              },
            ),
            if (_chapter != null && _verseCount != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _dropdown<int?>(
                      label: 'Desde',
                      value: _verseStart,
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Todo')),
                        for (var v = 1; v <= _verseCount!; v++)
                          DropdownMenuItem(value: v, child: Text('$v')),
                      ],
                      onChanged: (v) => setState(() {
                        _verseStart = v;
                        final end = _verseEnd;
                        if (v == null || (end != null && end <= v)) {
                          _verseEnd = null;
                        }
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dropdown<int?>(
                      label: 'Hasta',
                      value: _verseEnd,
                      items: [
                        const DropdownMenuItem(value: null, child: Text('—')),
                        if (_verseStart != null)
                          for (var v = _verseStart! + 1; v <= _verseCount!; v++)
                            DropdownMenuItem(value: v, child: Text('$v')),
                      ],
                      onChanged: _verseStart == null
                          ? null
                          : (v) => setState(() => _verseEnd = v),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              _current.format(book.name),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _current),
          child: const Text('Aceptar'),
        ),
      ],
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          menuMaxHeight: 400,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
