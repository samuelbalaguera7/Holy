import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../providers/marks_providers.dart';
import '../../providers/repository_providers.dart';
import '../../theme/highlight_palette.dart';

/// Fila de colores para resaltar un versículo + botón de favorito.
///
/// Tocar un color lo aplica; tocar el color actual (o el botón de quitar)
/// elimina el resaltado. Los cambios se ven al instante en el lector
/// porque todo se lee con Streams.
class VerseMarksControls extends ConsumerWidget {
  const VerseMarksControls({super.key, required this.verseId});

  final int verseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final repo = ref.read(verseMarksRepositoryProvider);
    final current = switch (ref.watch(verseHighlightProvider(verseId))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final isFavorite = switch (ref.watch(verseFavoriteProvider(verseId))) {
      AsyncData(:final value) => value,
      _ => false,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Resaltar', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final color in HighlightColor.values)
              _Swatch(
                color: HighlightPalette.background(color, theme.brightness),
                label: HighlightPalette.label(color),
                selected: color == current,
                onTap: () => color == current
                    ? repo.removeHighlight(verseId)
                    : repo.setHighlight(verseId, color),
              ),
            if (current != null)
              IconButton.outlined(
                tooltip: 'Quitar resaltado',
                icon: const Icon(Icons.format_color_reset_outlined, size: 20),
                onPressed: () => repo.removeHighlight(verseId),
              ),
          ],
        ),
        const SizedBox(height: 16),
        FilterChip(
          avatar: Icon(isFavorite ? Icons.star : Icons.star_border),
          showCheckmark: false,
          selected: isFavorite,
          label: Text(isFavorite ? 'En favoritos' : 'Agregar a favoritos'),
          onSelected: (_) =>
              repo.toggleFavorite(verseId, isFavorite: isFavorite),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: selected ? '$label (quitar)' : label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: selected
              ? Icon(Icons.check, size: 20, color: scheme.onSurface)
              : null,
        ),
      ),
    );
  }
}
