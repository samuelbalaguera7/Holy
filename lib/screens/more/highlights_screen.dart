import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../providers/marks_providers.dart';
import '../../theme/highlight_palette.dart';
import '../../widgets/bible/marked_verse_tile.dart';
import '../../widgets/empty_state.dart';
import '../bible/bible_home_screen.dart';

/// Todos los versículos resaltados, con filtro por color.
class HighlightsScreen extends ConsumerStatefulWidget {
  const HighlightsScreen({super.key});

  @override
  ConsumerState<HighlightsScreen> createState() => _HighlightsScreenState();
}

class _HighlightsScreenState extends ConsumerState<HighlightsScreen> {
  HighlightColor? _filter; // null = todos

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final highlights = ref.watch(highlightsListProvider(_filter));

    return Scaffold(
      appBar: AppBar(title: const Text('Resaltados')),
      body: Column(
        children: [
          // Filtros: "Todos" + un chip por color.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                for (final color in HighlightColor.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      avatar: CircleAvatar(
                        backgroundColor:
                            HighlightPalette.background(color, brightness),
                      ),
                      label: Text(HighlightPalette.label(color)),
                      selected: _filter == color,
                      onSelected: (_) => setState(() => _filter = color),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: highlights.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) {
                if (list.isEmpty) {
                  return EmptyState(_filter == null
                      ? 'Aún no has resaltado versículos. En la Biblia, toca '
                          'un versículo y elige un color.'
                      : 'No hay versículos resaltados en '
                          '${HighlightPalette.label(_filter!).toLowerCase()}.',
                      icon: Icons.format_color_fill);
                }
                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (context, i) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final item = list[i];
                    return MarkedVerseTile(
                      item: item,
                      accent: HighlightPalette.background(item.color!, brightness),
                      onTap: () => openChapter(
                        context,
                        item.verse.bookId,
                        item.verse.chapter,
                        verse: item.verse.verse,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
