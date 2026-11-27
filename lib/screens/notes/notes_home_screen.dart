import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/home_shell_scope.dart';
import '../../models/section_summary.dart';
import '../../providers/notes_providers.dart';
import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/empty_state.dart';
import 'note_search_screen.dart';
import 'section_notes_screen.dart';

/// Pestaña principal de Notas, con dos formas de organizar:
/// por libro de la Biblia y por secciones personalizadas.
class NotesHomeScreen extends StatelessWidget {
  const NotesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: const DrawerMenuButton(),
          title: const Text('Anotaciones'),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Buscar en las notas',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const NoteSearchScreen())),
            ),
          ],
          bottom: const TabBar(
            tabs: [Tab(text: 'Libros'), Tab(text: 'Mis secciones')],
          ),
        ),
        body: const TabBarView(
          children: [_BooksTab(), _CustomSectionsTab()],
        ),
      ),
    );
  }
}

void _openSection(BuildContext context, SectionSummary section) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => SectionNotesScreen(section: section)),
  );
}

// -----------------------------------------------------------------------
// Pestaña "Libros"
// -----------------------------------------------------------------------

class _BooksTab extends ConsumerWidget {
  const _BooksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(bookSectionsProvider);
    return sections.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) {
        // Lista plana con encabezados: [AT, Génesis, ..., NT, Mateo, ...]
        final items = <Object>[];
        bool? lastWasOld;
        for (final s in list) {
          if (s.isOldTestament != lastWasOld) {
            items.add(s.isOldTestament ? 'Antiguo Testamento' : 'Nuevo Testamento');
            lastWasOld = s.isOldTestament;
          }
          items.add(s);
        }

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final item = items[i];
            if (item is String) return _Header(item);
            final section = item as SectionSummary;
            return ListTile(
              title: Text(section.name),
              trailing: section.noteCount > 0
                  ? _CountPill(section.noteCount)
                  : null,
              onTap: () => _openSection(context, section),
            );
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge
            ?.copyWith(color: theme.colorScheme.primary),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$count',
        style: TextStyle(color: scheme.onSecondaryContainer),
      ),
    );
  }
}

// -----------------------------------------------------------------------
// Pestaña "Mis secciones"
// -----------------------------------------------------------------------

enum _SectionAction { rename, delete }

class _CustomSectionsTab extends ConsumerWidget {
  const _CustomSectionsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(customSectionsProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nueva sección'),
      ),
      body: sections.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const EmptyState(
              'Crea secciones para organizar tus notas a tu manera, '
              'por ejemplo "Sermones" o "Estudios de grupo".',
              icon: Icons.folder_outlined,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88), // espacio para el botón
            itemCount: list.length,
            itemBuilder: (context, i) {
              final section = list[i];
              return ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(section.name),
                subtitle: Text(notesCountLabel(section.noteCount)),
                onTap: () => _openSection(context, section),
                trailing: PopupMenuButton<_SectionAction>(
                  onSelected: (action) => switch (action) {
                    _SectionAction.rename => _rename(context, ref, section),
                    _SectionAction.delete => _delete(context, ref, section),
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                        value: _SectionAction.rename, child: Text('Renombrar')),
                    PopupMenuItem(
                        value: _SectionAction.delete, child: Text('Eliminar')),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await showTextInputDialog(
      context,
      title: 'Nueva sección',
      hintText: 'Ej.: Sermones',
      confirmLabel: 'Crear',
    );
    if (name == null) return;
    await ref.read(notesRepositoryProvider).createCustomSection(name);
  }

  Future<void> _rename(
      BuildContext context, WidgetRef ref, SectionSummary section) async {
    final name = await showTextInputDialog(
      context,
      title: 'Renombrar sección',
      initialValue: section.name,
    );
    if (name == null || name == section.name) return;
    await ref.read(notesRepositoryProvider).renameSection(section.id, name);
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, SectionSummary section) async {
    // Solo se pide confirmación si hay notas que se perderían.
    if (section.noteCount > 0) {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Eliminar "${section.name}"',
        message: 'Esta sección tiene ${notesCountLabel(section.noteCount)}. '
            'Se eliminarán junto con la sección y no se podrán recuperar.',
        confirmLabel: 'Eliminar',
        destructive: true,
      );
      if (!confirmed) return;
    }
    await ref.read(notesRepositoryProvider).deleteSection(section.id);
  }
}
