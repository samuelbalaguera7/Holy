import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/enums.dart';
import '../../providers/bible_providers.dart';

/// Ficha de una palabra del diccionario, con los versículos donde aparece.
/// [onOpenVerse] se llama al tocar uno (para abrirlo en la Biblia).
Future<void> showDictionaryEntrySheet(
  BuildContext context,
  DictionaryEntry entry, {
  void Function(Verse verse)? onOpenVerse,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _DictionaryEntryView(entry: entry, onOpenVerse: onOpenVerse),
  );
}

class _DictionaryEntryView extends ConsumerWidget {
  const _DictionaryEntryView({required this.entry, this.onOpenVerse});

  final DictionaryEntry entry;
  final void Function(Verse verse)? onOpenVerse;

  String get _language => switch (entry.language) {
        OriginalLanguage.hebrew => 'Hebreo',
        OriginalLanguage.aramaic => 'Arameo',
        OriginalLanguage.greek => 'Griego',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final verses = ref.watch(dictionaryVersesProvider(entry.id));
    final muted = theme.colorScheme.onSurfaceVariant;
    final pronunciation = [entry.transliteration, entry.pronunciation]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(' · ');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.spanishWord, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(entry.originalWord, style: theme.textTheme.headlineMedium),
          if (pronunciation.isNotEmpty)
            Text(pronunciation,
                style: theme.textTheme.bodyLarge?.copyWith(color: muted)),
          const SizedBox(height: 4),
          Text(
            [_language, if (entry.strongNumber != null) 'Strong ${entry.strongNumber}']
                .join(' · '),
            style: theme.textTheme.labelLarge
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          const Divider(height: 32),
          Text(entry.meaning, style: theme.textTheme.titleMedium),
          if (entry.definition != null && entry.definition!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(entry.definition!,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
          ],
          // Versículos donde aparece (solo si hay datos de enlace).
          ...switch (verses) {
            AsyncData(:final value) when value.isNotEmpty => [
                const Divider(height: 32),
                Text('Aparece en', style: theme.textTheme.titleSmall),
                for (final item in value)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${item.bookName} ${item.verse.chapter}:${item.verse.verse}',
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                    subtitle: Text(item.verse.content,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    onTap: onOpenVerse == null
                        ? null
                        : () {
                            Navigator.pop(context);
                            onOpenVerse!(item.verse);
                          },
                  ),
              ],
            _ => const <Widget>[],
          },
        ],
      ),
    );
  }
}
