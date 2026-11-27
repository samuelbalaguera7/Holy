import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../providers/reading_providers.dart';
import '../../providers/repository_providers.dart';
import '../../services/book_import.dart';
import '../../services/shared_file_service.dart';
import '../../utils/streak.dart';
import '../../widgets/dialogs.dart';
import 'book_screen.dart';

/// Color de la racha (fuego).
const streakColor = Color(0xFFE8743B);

/// "Mis libros": los libros .md cargados, con su avance y su racha.
class MyBooksScreen extends ConsumerStatefulWidget {
  const MyBooksScreen({super.key});

  @override
  ConsumerState<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends ConsumerState<MyBooksScreen> {
  bool _importing = false;

  Future<void> _import() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final file = await SharedFileService.pickTextFile();
      if (file == null || !mounted) return;
      if (!const ['md', 'markdown', 'txt'].contains(file.extension)) {
        messenger.showSnackBar(const SnackBar(
            content: Text('Elige un archivo .md (Markdown) o .txt.')));
        return;
      }
      setState(() => _importing = true);
      // RENDIMIENTO: separar un libro grande en capítulos se hace en otro
      // hilo; la pantalla sigue fluida.
      final book = await compute(parseMarkdownBookJob, (file.text, file.name));
      if (!mounted) return;
      setState(() => _importing = false);
      final title = await showTextInputDialog(
        context,
        title: 'Agregar libro (${book.chapters.length} '
            '${book.chapters.length == 1 ? 'capítulo' : 'capítulos'})',
        initialValue: book.title,
        hintText: 'Nombre del libro',
        confirmLabel: 'Agregar',
      );
      if (title == null || !mounted) return;
      setState(() => _importing = true);
      final id = await ref
          .read(readingRepositoryProvider)
          .importBook(book, title: title);
      if (!mounted) return;
      navigator.push(MaterialPageRoute(builder: (_) => BookScreen(bookId: id)));
    } on FilePickException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo cargar: $e')));
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final books = ref.watch(readingBooksProvider);
    final stats = switch (ref.watch(bookStatsProvider)) {
      AsyncData(:final value) => value,
      _ => const <int, BookStats>{},
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis libros'),
        bottom: _importing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(minHeight: 3),
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importing ? null : _import,
        icon: const Icon(Icons.upload_file),
        label: const Text('Cargar libro'),
      ),
      body: books.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_library_outlined,
                          size: 56, color: theme.colorScheme.primary),
                      const SizedBox(height: 16),
                      Text('Aún no tienes libros',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Toca "Cargar libro" y elige un archivo .md. '
                        'Holy lo divide en capítulos usando sus títulos '
                        '(# Capítulo 1, ## …).',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: list.length,
                itemBuilder: (context, i) => _BookTile(
                  book: list[i],
                  stats: stats[list[i].id] ?? BookStats.empty,
                ),
              ),
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book, required this.stats});

  final ReadingBook book;
  final BookStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = book.chapterCount == 0 ? 1 : book.chapterCount;
    final streak = stats.streak.current;
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => BookScreen(bookId: book.id))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 62,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.menu_book, color: scheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium),
                    if (book.author.isNotEmpty)
                      Text(book.author,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: stats.readCount / total,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text('${stats.readCount} de ${book.chapterCount} capítulos',
                            style: theme.textTheme.labelMedium),
                        const Spacer(),
                        if (streak > 0) ...[
                          Icon(Icons.local_fire_department,
                              size: 18,
                              color: stats.streak.readToday
                                  ? streakColor
                                  : scheme.outline),
                          Text(streakLabel(streak),
                              style: theme.textTheme.labelMedium),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
