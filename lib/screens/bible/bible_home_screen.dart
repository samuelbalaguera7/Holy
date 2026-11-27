import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/home_shell_scope.dart';
import '../../data/database/app_database.dart';
import '../../models/enums.dart';
import '../../providers/bible_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/bible/chapter_grid.dart';
import 'chapter_reader_screen.dart';

/// Pestaña Biblia: libros agrupados por testamento, con acceso rápido
/// al último capítulo leído.
class BibleHomeScreen extends ConsumerWidget {
  const BibleHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider);
    final last = ref.watch(lastReadingProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const DrawerMenuButton(),
        title: const Text('Biblia'),
      ),
      body: books.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (map) {
          // Lista plana: [continuar?, encabezado AT, libros..., encabezado NT, ...]
          final items = <Object>[];
          if (last != null && map[last.bookId] != null) items.add(last);
          Testament? current;
          for (final book in map.values) {
            if (book.testament != current) {
              current = book.testament;
              items.add(current);
            }
            items.add(book);
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) => switch (items[i]) {
              final Book book => ListTile(
                  title: Text(book.name),
                  trailing: Text(
                    '${book.chapterCount}',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.outline),
                  ),
                  onTap: () => openBook(context, book),
                ),
              final Testament t => _Header(
                  t == Testament.oldTestament
                      ? 'Antiguo Testamento'
                      : 'Nuevo Testamento',
                ),
              final ChapterKey key => _ContinueCard(
                  label: '${map[key.bookId]!.name} ${key.chapter}',
                  onTap: () => openChapter(context, key.bookId, key.chapter),
                ),
              _ => const SizedBox.shrink(),
            },
          );
        },
      ),
    );
  }
}

/// Abre un libro: si tiene un solo capítulo va directo a la lectura.
void openBook(BuildContext context, Book book) {
  if (book.chapterCount == 1) {
    openChapter(context, book.id, 1);
    return;
  }
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(title: Text(book.name)),
      body: ChapterGrid(
        chapterCount: book.chapterCount,
        onSelected: (chapter) => openChapter(context, book.id, chapter),
      ),
    ),
  ));
}

/// Abre el lector. [verse] hace que se desplace hasta ese versículo.
void openChapter(BuildContext context, int bookId, int chapter, {int? verse}) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) =>
        ChapterReaderScreen(bookId: bookId, chapter: chapter, verse: verse),
  ));
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(text,
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card.filled(
        child: ListTile(
          leading: const Icon(Icons.bookmark_outline),
          title: const Text('Continuar leyendo'),
          subtitle: Text(label),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
