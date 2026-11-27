import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../providers/notes_providers.dart';
import '../../utils/formatters.dart';
import '../../utils/markdown_utils.dart';
import '../../widgets/empty_state.dart';
import 'note_screen.dart';

/// Búsqueda global en todas las notas (títulos y contenido).
class NoteSearchScreen extends ConsumerStatefulWidget {
  const NoteSearchScreen({super.key});

  @override
  ConsumerState<NoteSearchScreen> createState() => _NoteSearchScreenState();
}

class _NoteSearchScreenState extends ConsumerState<NoteSearchScreen> {
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// RENDIMIENTO: espera 250 ms después de la última tecla antes de buscar,
  /// así no se lanza una consulta por cada letra.
  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Buscar en tus notas',
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
        ),
      ),
      body: _query.length < 2
          ? const EmptyState('Escribe al menos 2 letras para buscar en todas tus notas.',
              icon: Icons.search)
          : ref.watch(noteSearchProvider(_query)).when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (list) => list.isEmpty
                    ? EmptyState('No hay notas con "$_query".', icon: Icons.search_off)
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final note = list[i];
                          return ListTile(
                            title: Text(
                                note.title.isEmpty ? 'Sin título' : note.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            subtitle: Text(_snippet(note), maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            trailing: Text(formatDate(note.createdAt),
                                style: theme.textTheme.labelSmall),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => NoteScreen(
                                    sectionId: note.sectionId, noteId: note.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
    );
  }

  /// Fragmento del contenido alrededor de la palabra buscada.
  String _snippet(Note note) {
    final plain = markdownToPlainText(note.contentMarkdown);
    final index = plain.toLowerCase().indexOf(_query.toLowerCase());
    if (index < 0) return plain;
    final start = (index - 40).clamp(0, plain.length);
    return '${start > 0 ? '…' : ''}${plain.substring(start)}';
  }
}
