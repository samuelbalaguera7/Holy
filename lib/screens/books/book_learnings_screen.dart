import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/reading_providers.dart';
import '../../widgets/markdown/markdown_view.dart';
import 'chapter_learning_screen.dart';

/// Todo lo aprendido en un libro, capítulo por capítulo.
class BookLearningsScreen extends ConsumerWidget {
  const BookLearningsScreen({super.key, required this.bookId});

  final int bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final book = switch (ref.watch(readingBookProvider(bookId))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final learnings = ref.watch(bookLearningsProvider(bookId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lo que aprendí'),
      ),
      body: learnings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Cuando termines un capítulo, escribe lo que aprendiste '
                    'y aparecerá aquí.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                itemCount: list.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                      child: Text(book?.title ?? '',
                          style: theme.textTheme.titleLarge),
                    );
                  }
                  final item = list[i - 1];
                  return Card.outlined(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) =>
                            ChapterLearningScreen(chapterId: item.chapterId),
                      )),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Capítulo ${item.position + 1} · ${item.title}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary),
                            ),
                            const SizedBox(height: 8),
                            MarkdownView(item.learned),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
