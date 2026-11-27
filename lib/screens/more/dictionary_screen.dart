import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../providers/bible_providers.dart';
import '../../widgets/bible/dictionary_entry_sheet.dart';
import '../../widgets/empty_state.dart';
import '../bible/bible_home_screen.dart';

/// Buscador del diccionario: por palabra en español o número de Strong.
class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = ref.watch(dictionarySearchProvider(_query));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Buscar palabra o Strong (H430, G25)',
            border: InputBorder.none,
          ),
          // Búsqueda local con LIMIT 50: es instantánea, no hace falta esperar.
          onChanged: (text) => setState(() => _query = text),
        ),
      ),
      body: results.when(
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(_query.trim().isEmpty
                ? 'El diccionario aún no tiene palabras.'
                : 'Sin resultados para "${_query.trim()}".',
                icon: Icons.translate);
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final entry = list[i];
              return ListTile(
                title: Text(entry.spanishWord),
                subtitle: Text(
                  '${entry.originalWord}'
                  '${entry.transliteration == null ? '' : ' · ${entry.transliteration}'}',
                ),
                trailing: Text(
                  entry.strongNumber ?? _languageShort(entry.language),
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
                onTap: () => showDictionaryEntrySheet(
                  context,
                  entry,
                  onOpenVerse: (verse) => openChapter(
                    context,
                    verse.bookId,
                    verse.chapter,
                    verse: verse.verse,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _languageShort(OriginalLanguage language) => switch (language) {
        OriginalLanguage.hebrew => 'Heb.',
        OriginalLanguage.aramaic => 'Aram.',
        OriginalLanguage.greek => 'Gr.',
      };
}
