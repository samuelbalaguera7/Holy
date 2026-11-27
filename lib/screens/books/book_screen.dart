import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/reading_providers.dart';
import '../../providers/repository_providers.dart';
import '../../repositories/reading_repository.dart';
import '../../utils/formatters.dart';
import '../../utils/streak.dart';
import '../../widgets/dialogs.dart';
import 'book_learnings_screen.dart';
import 'book_reader_screen.dart';
import 'my_books_screen.dart';

enum _BookAction { learnings, rename, delete }

/// Un libro: avance, racha y la lista de capítulos.
class BookScreen extends ConsumerWidget {
  const BookScreen({super.key, required this.bookId});

  final int bookId;

  void _open(BuildContext context, int position) =>
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BookReaderScreen(bookId: bookId, initialPosition: position),
      ));

  Future<void> _action(BuildContext context, WidgetRef ref, _BookAction action,
      String title) async {
    final repo = ref.read(readingRepositoryProvider);
    switch (action) {
      case _BookAction.learnings:
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => BookLearningsScreen(bookId: bookId)));
      case _BookAction.rename:
        final name = await showTextInputDialog(context,
            title: 'Nombre del libro', initialValue: title);
        if (name != null && name.trim().isNotEmpty) {
          await repo.rename(bookId, name);
        }
      case _BookAction.delete:
        final ok = await showConfirmDialog(
          context,
          title: 'Eliminar libro',
          message: 'Se borrarán el libro, su avance y lo que escribiste en '
              'cada capítulo. No se puede deshacer.',
          confirmLabel: 'Eliminar',
          destructive: true,
        );
        if (!ok || !context.mounted) return;
        Navigator.of(context).pop();
        await repo.delete(bookId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final book = switch (ref.watch(readingBookProvider(bookId))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final chapters = switch (ref.watch(chapterIndexProvider(bookId))) {
      AsyncData(:final value) => value,
      _ => const <ChapterSummary>[],
    };
    if (book == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()));
    }
    final readCount = chapters.where((c) => c.isRead).length;
    final streak = Streak.fromDates([
      for (final c in chapters)
        if (c.readAt != null) c.readAt!,
    ]);
    final total = chapters.isEmpty ? 1 : chapters.length;
    final resume = book.lastChapter
        .clamp(0, chapters.isEmpty ? 0 : chapters.length - 1)
        .toInt();

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<_BookAction>(
            onSelected: (a) => _action(context, ref, a, book.title),
            itemBuilder: (_) => const [
              PopupMenuItem(
                  value: _BookAction.learnings, child: Text('Lo que aprendí')),
              PopupMenuItem(
                  value: _BookAction.rename, child: Text('Cambiar nombre')),
              PopupMenuItem(
                  value: _BookAction.delete, child: Text('Eliminar libro')),
            ],
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: chapters.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                color: scheme.surfaceContainerHigh,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (book.author.isNotEmpty) ...[
                        Text(book.author,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                        const SizedBox(height: 8),
                      ],
                      // Racha de este libro.
                      Row(
                        children: [
                          Icon(Icons.local_fire_department,
                              size: 34,
                              color: streak.current > 0
                                  ? streakColor
                                  : scheme.outline),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  streak.current > 0
                                      ? '${streakLabel(streak.current)} seguidos'
                                      : 'Sin racha',
                                  style: theme.textTheme.titleLarge,
                                ),
                                Text(
                                  streak.current > 0 && !streak.readToday
                                      ? 'Lee un capítulo hoy para no perderla'
                                      : streak.best > 0
                                          ? 'Mejor racha: ${streakLabel(streak.best)}'
                                          : 'Termina un capítulo para empezarla',
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LinearProgressIndicator(
                        value: readCount / total,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      const SizedBox(height: 6),
                      Text('$readCount de ${chapters.length} capítulos leídos',
                          style: theme.textTheme.labelMedium),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: chapters.isEmpty
                              ? null
                              : () => _open(context, resume),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(readCount == 0 && resume == 0
                              ? 'Empezar a leer'
                              : 'Continuar: ${chapters.isEmpty ? '' : chapters[resume].title}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          final c = chapters[i - 1];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: Icon(
              c.isRead ? Icons.check_circle : Icons.radio_button_unchecked,
              color: c.isRead ? scheme.primary : scheme.outline,
            ),
            title: Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: c.isRead ? Text('Leído el ${formatDate(c.readAt!)}') : null,
            trailing: c.hasLearned
                ? Icon(Icons.lightbulb, size: 20, color: scheme.tertiary)
                : null,
            onTap: () => _open(context, c.position),
          );
        },
      ),
    );
  }
}
