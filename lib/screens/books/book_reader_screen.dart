import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/reading_providers.dart';
import '../../providers/repository_providers.dart';
import '../../repositories/reading_repository.dart';
import '../../utils/formatters.dart';
import '../../utils/streak.dart';
import '../../widgets/books/book_text.dart';
import '../../widgets/markdown/markdown_view.dart';
import 'chapter_learning_screen.dart';

/// Lector de un libro: un capítulo por página (se desliza como la Biblia).
///
/// RENDIMIENTO: PageView.builder solo construye la página visible (y la
/// vecina al deslizar); cada página lee SOLO el texto de su capítulo y lo
/// muestra con una lista perezosa (ListView.builder).
class BookReaderScreen extends ConsumerStatefulWidget {
  const BookReaderScreen({
    super.key,
    required this.bookId,
    required this.initialPosition,
  });

  final int bookId;
  final int initialPosition;

  @override
  ConsumerState<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends ConsumerState<BookReaderScreen> {
  late final _pages = PageController(initialPage: widget.initialPosition);
  late int _current = widget.initialPosition;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref
        .read(readingRepositoryProvider)
        .setLastChapter(widget.bookId, widget.initialPosition));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _onPage(int page) {
    setState(() => _current = page);
    ref.read(readingRepositoryProvider).setLastChapter(widget.bookId, page);
  }

  void _goTo(int page) => _pages.animateToPage(page,
      duration: const Duration(milliseconds: 280), curve: Curves.easeOut);

  Future<void> _showIndex(List<ChapterSummary> chapters) async {
    final page = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView.builder(
          controller: controller,
          itemCount: chapters.length,
          itemBuilder: (context, i) {
            final c = chapters[i];
            final scheme = Theme.of(context).colorScheme;
            return ListTile(
              selected: i == _current,
              leading: Icon(
                c.isRead ? Icons.check_circle : Icons.radio_button_unchecked,
                color: c.isRead ? scheme.primary : scheme.outline,
              ),
              title: Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: c.hasLearned
                  ? Icon(Icons.lightbulb, size: 18, color: scheme.tertiary)
                  : null,
              onTap: () => Navigator.pop(context, i),
            );
          },
        ),
      ),
    );
    if (page != null) _pages.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    final book = switch (ref.watch(readingBookProvider(widget.bookId))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final chapters = switch (ref.watch(chapterIndexProvider(widget.bookId))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(book?.title ?? '',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (chapters != null && chapters.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.format_list_bulleted),
              tooltip: 'Capítulos',
              onPressed: () => _showIndex(chapters),
            ),
        ],
      ),
      body: chapters == null
          ? const Center(child: CircularProgressIndicator())
          : PageView.builder(
              controller: _pages,
              itemCount: chapters.length,
              onPageChanged: _onPage,
              itemBuilder: (context, i) => _ChapterPage(
                key: ValueKey(chapters[i].id),
                bookId: widget.bookId,
                summary: chapters[i],
                total: chapters.length,
                allChapters: chapters,
                onNext: i + 1 < chapters.length ? () => _goTo(i + 1) : null,
              ),
            ),
    );
  }
}

class _ChapterPage extends ConsumerStatefulWidget {
  const _ChapterPage({
    super.key,
    required this.bookId,
    required this.summary,
    required this.total,
    required this.allChapters,
    this.onNext,
  });

  final int bookId;
  final ChapterSummary summary;
  final int total;
  final List<ChapterSummary> allChapters;
  final VoidCallback? onNext;

  @override
  ConsumerState<_ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends ConsumerState<_ChapterPage> {
  String? _parsedFrom;
  List<BookItem> _items = const [];

  /// RENDIMIENTO: el texto se divide en bloques una sola vez (no en cada
  /// reconstrucción, por ejemplo al marcar el capítulo como leído).
  List<BookItem> _itemsFor(String content) {
    if (!identical(content, _parsedFrom) && content != _parsedFrom) {
      _parsedFrom = content;
      _items = parseBookItems(content);
    }
    return _items;
  }

  Future<void> _finish() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final now = DateTime.now();
    await ref.read(readingRepositoryProvider).setRead(widget.summary.id, now);
    // Racha del libro incluyendo este capítulo.
    final streak = Streak.fromDates([
      for (final c in widget.allChapters)
        if (c.readAt != null && c.id != widget.summary.id) c.readAt!,
      now,
    ]);
    messenger.showSnackBar(SnackBar(
      content: Text(streak.current > 1
          ? '¡Capítulo terminado! 🔥 ${streakLabel(streak.current)} seguidos'
          : '¡Capítulo terminado! 🔥 Empezaste tu racha'),
    ));
    if (!mounted) return;
    // Enseguida: ¿qué aprendí en este capítulo?
    navigator.push(MaterialPageRoute(
      builder: (_) => ChapterLearningScreen(chapterId: widget.summary.id),
    ));
  }

  Future<void> _unmark() =>
      ref.read(readingRepositoryProvider).setRead(widget.summary.id, null);

  void _editLearned() => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ChapterLearningScreen(chapterId: widget.summary.id),
      ));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final chapter = switch (ref.watch(readingChapterProvider(widget.summary.id))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (chapter == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final items = _itemsFor(chapter.content);
    final readAt = chapter.readAt;
    final learned = chapter.learned.trim();

    return SelectionArea(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        itemCount: items.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CAPÍTULO ${widget.summary.position + 1} DE ${widget.total}',
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary, letterSpacing: 1.4),
                  ),
                  const SizedBox(height: 6),
                  Text(chapter.title, style: theme.textTheme.headlineSmall),
                ],
              ),
            );
          }
          if (i <= items.length) return BookItemView(items[i - 1]);

          // --- Final del capítulo: marcar como leído y lo aprendido.
          return SelectionContainer.disabled(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(),
                  const SizedBox(height: 12),
                  if (readAt == null)
                    FilledButton.icon(
                      onPressed: _finish,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Terminé este capítulo'),
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                    )
                  else
                    Row(
                      children: [
                        Icon(Icons.check_circle, color: scheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('Leído el ${formatDate(readAt)}',
                              style: theme.textTheme.titleSmall),
                        ),
                        TextButton(
                            onPressed: _unmark, child: const Text('Desmarcar')),
                      ],
                    ),
                  const SizedBox(height: 12),
                  if (learned.isNotEmpty)
                    Card.outlined(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _editLearned,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.lightbulb,
                                      size: 18, color: scheme.tertiary),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text('Lo que aprendí',
                                        style: theme.textTheme.titleSmall),
                                  ),
                                  Icon(Icons.edit_outlined,
                                      size: 18, color: scheme.outline),
                                ],
                              ),
                              const SizedBox(height: 8),
                              MarkdownView(learned),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (readAt != null)
                    OutlinedButton.icon(
                      onPressed: _editLearned,
                      icon: const Icon(Icons.lightbulb_outline),
                      label: const Text('Escribir lo que aprendí'),
                    ),
                  if (widget.onNext != null) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: widget.onNext,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Siguiente capítulo'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
