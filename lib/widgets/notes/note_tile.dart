import 'package:flutter/material.dart';

import '../../models/note_card_data.dart';
import '../../theme/book_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/markdown_utils.dart';

/// Tarjeta de nota: referencia destacada arriba, línea de color según el
/// libro, título (si es distinto de la referencia), vista previa y fecha.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.data,
    required this.referenceLabel,
    required this.onTap,
    this.fallbackBookId,
    this.showUpdatedDate = false,
  });

  final NoteCardData data;

  /// Texto de las referencias ya formateado ("Juan 3:16; Romanos 5:8").
  /// RENDIMIENTO: lo calcula la lista una vez, no cada tarjeta.
  final String referenceLabel;
  final VoidCallback onTap;

  /// Libro de la sección (para el color si la nota no tiene referencias).
  final int? fallbackBookId;
  final bool showUpdatedDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = data.note;
    final bookId = data.references.isNotEmpty
        ? data.references.first.bookId
        : fallbackBookId;
    final preview = markdownToPlainText(note.contentMarkdown);
    final showTitle = note.title.isNotEmpty && note.title != referenceLabel;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 5,
                  color: bookId == null ? scheme.outlineVariant : bookGroupColor(bookId),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (referenceLabel.isNotEmpty)
                          Text(referenceLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(color: scheme.primary)),
                        if (showTitle) ...[
                          const SizedBox(height: 2),
                          Text(note.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium),
                        ],
                        // Autor (solo lo tienen las notas personales).
                        if (note.author.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(note.author.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600)),
                        ],
                        if (preview.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(preview,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant, height: 1.4)),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          showUpdatedDate
                              ? 'Editada ${formatDate(note.updatedAt)}'
                              : formatDate(note.createdAt),
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: scheme.outline),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
