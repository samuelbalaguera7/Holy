import 'package:flutter/material.dart';

/// Cuadrícula con los números de capítulo de un libro.
class ChapterGrid extends StatelessWidget {
  const ChapterGrid({
    super.key,
    required this.chapterCount,
    required this.onSelected,
    this.current,
  });

  final int chapterCount;
  final ValueChanged<int> onSelected;

  /// Capítulo que se está leyendo (se marca con otro color).
  final int? current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 64,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: chapterCount,
      itemBuilder: (context, i) {
        final chapter = i + 1;
        final isCurrent = chapter == current;
        return Material(
          color: isCurrent
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelected(chapter),
            child: Center(
              child: Text(
                '$chapter',
                style: TextStyle(
                  color: isCurrent
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
