import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/marked_passage.dart';
import '../../providers/marks_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/bible/marked_verse_tile.dart';
import '../../widgets/empty_state.dart';
import '../bible/bible_home_screen.dart';

/// Versículos favoritos, los agregados más recientemente primero.
/// Tocar uno abre la Biblia en ese versículo; deslizarlo lo quita.
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  /// Versículos deslizados que se ocultan de inmediato. Dismissible exige
  /// que el elemento salga de la lista en ese mismo instante, antes de
  /// que la base de datos confirme el borrado.
  final _hidden = <String>{};

  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoritesListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: favorites.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (all) {
          // Cuando la base ya confirmó el borrado, el id deja de ocultarse;
          // así, si se vuelve a marcar como favorito, aparece de nuevo.
          final ids = {for (final f in all) f.key};
          _hidden.removeWhere((id) => !ids.contains(id));
          final list =
              all.where((f) => !_hidden.contains(f.key)).toList();
          if (list.isEmpty) {
            return const EmptyState(
              'Aún no tienes favoritos. En la Biblia, toca un versículo '
              'y elige "Agregar a favoritos".',
              icon: Icons.star_outline,
            );
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (context, i) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final item = list[i];
              return Dismissible(
                key: ValueKey(item.key),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: const Icon(Icons.star_outline),
                ),
                onDismissed: (_) => _remove(item),
                child: MarkedVerseTile(
                  item: item,
                  onTap: () => openChapter(
                    context,
                    item.verse.bookId,
                    item.verse.chapter,
                    verse: item.verse.verse,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Quita el favorito y ofrece deshacer (conservando la fecha original).
  Future<void> _remove(MarkedPassage item) async {
    final repo = ref.read(verseMarksRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _hidden.add(item.key));
    await repo.removeFavorites(item.verseIds);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${item.reference} quitado de favoritos'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () async {
            await repo.addFavorites(item.verseIds, at: item.markedAt);
            if (mounted) setState(() => _hidden.remove(item.key));
          },
        ),
      ));
  }
}
