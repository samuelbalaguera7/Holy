import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/enums.dart';
import '../../providers/commentary_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/markdown/markdown_view.dart';
import '../bible/bible_home_screen.dart';

const _source = 'Comentario de Matthew Henry';

/// Comentarios Bíblicos: lista de libros por testamento.
class CommentaryHomeScreen extends ConsumerWidget {
  const CommentaryHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(booksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Comentarios Bíblicos')),
      body: books.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (map) {
          final items = <Object>[];
          Testament? current;
          for (final book in map.values) {
            if (book.testament != current) {
              current = book.testament;
              items.add(book.testament == Testament.oldTestament
                  ? 'Antiguo Testamento'
                  : 'Nuevo Testamento');
            }
            items.add(book);
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) => switch (items[i]) {
              final Book book => ListTile(
                  title: Text(book.name),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CommentaryBookScreen(book: book),
                  )),
                ),
              final String header => _Header(header),
              _ => const SizedBox.shrink(),
            },
          );
        },
      ),
    );
  }
}

/// Un libro: introducción y capítulos.
class CommentaryBookScreen extends ConsumerWidget {
  const CommentaryBookScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final intro = ref.watch(bookIntroProvider(book.id));
    return Scaffold(
      appBar: AppBar(title: Text(book.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          ...switch (intro) {
            AsyncData(:final value?) => [
                Text('Introducción', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SelectionArea(child: MarkdownView(value)),
                const SizedBox(height: 24),
              ],
            _ => const <Widget>[],
          },
          Text('Capítulos', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var c = 1; c <= book.chapterCount; c++)
                SizedBox(
                  width: 52,
                  height: 44,
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => openCommentaryChapter(context, book, c),
                    child: Text('$c'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Abre el comentario de un capítulo. [sectionId] lo desplaza a esa sección.
void openCommentaryChapter(BuildContext context, Book book, int chapter,
    {int? sectionId, bool replace = false}) {
  final route = MaterialPageRoute<void>(
    builder: (_) => CommentaryChapterScreen(
        book: book, chapter: chapter, sectionId: sectionId),
  );
  replace
      ? Navigator.of(context).pushReplacement(route)
      : Navigator.of(context).push(route);
}

/// Comentario completo de un capítulo: resumen y secciones por pasaje.
class CommentaryChapterScreen extends ConsumerStatefulWidget {
  const CommentaryChapterScreen({
    super.key,
    required this.book,
    required this.chapter,
    this.sectionId,
  });

  final Book book;
  final int chapter;

  /// Sección a mostrar primero (al llegar desde el panel de un versículo).
  final int? sectionId;

  @override
  ConsumerState<CommentaryChapterScreen> createState() =>
      _CommentaryChapterScreenState();
}

class _CommentaryChapterScreenState
    extends ConsumerState<CommentaryChapterScreen> {
  final _targetKey = GlobalKey();
  bool _scrolled = false;

  void _scrollToTarget() {
    final ctx = _targetKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          alignment: 0.05, duration: const Duration(milliseconds: 300));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final book = widget.book;
    final data = ref.watch(
        chapterCommentaryProvider((bookId: book.id, chapter: widget.chapter)));

    return Scaffold(
      appBar: AppBar(title: Text('${book.name} ${widget.chapter}')),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (commentary) {
          if (widget.sectionId != null && !_scrolled) {
            _scrolled = true;
            WidgetsBinding.instance
                .addPostFrameCallback((_) => _scrollToTarget());
          }
          final outline = commentary.outline;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_source,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: theme.colorScheme.primary)),
                  if (outline != null) ...[
                    const SizedBox(height: 12),
                    Card.filled(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(outline,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(height: 1.5)),
                      ),
                    ),
                  ],
                  for (final section in commentary.sections) ...[
                    const SizedBox(height: 24),
                    Row(
                      key: section.id == widget.sectionId ? _targetKey : null,
                      children: [
                        Expanded(
                          child: Text(commentaryRangeLabel(section),
                              style: theme.textTheme.titleMedium),
                        ),
                        TextButton.icon(
                          onPressed: () => openChapter(
                              context, book.id, widget.chapter,
                              verse: section.verseStart),
                          icon: const Icon(Icons.menu_book_outlined, size: 18),
                          label: const Text('Leer'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    MarkdownView(section.content),
                  ],
                  const SizedBox(height: 32),
                  _ChapterNavigation(book: book, chapter: widget.chapter),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Botones para ir al capítulo anterior o siguiente del mismo libro.
class _ChapterNavigation extends StatelessWidget {
  const _ChapterNavigation({required this.book, required this.chapter});

  final Book book;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (chapter > 1)
          OutlinedButton.icon(
            onPressed: () =>
                openCommentaryChapter(context, book, chapter - 1, replace: true),
            icon: const Icon(Icons.chevron_left),
            label: Text('Capítulo ${chapter - 1}'),
          ),
        const Spacer(),
        if (chapter < book.chapterCount)
          OutlinedButton.icon(
            onPressed: () =>
                openCommentaryChapter(context, book, chapter + 1, replace: true),
            icon: const Icon(Icons.chevron_right),
            label: Text('Capítulo ${chapter + 1}'),
          ),
      ],
    );
  }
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
