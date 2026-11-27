import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/enums.dart';
import '../../providers/bible_providers.dart';
import '../../providers/commitment_providers.dart';
import '../../providers/fast_providers.dart';
import '../../providers/home_providers.dart';
import '../../providers/notes_providers.dart';
import '../../providers/prayer_providers.dart';
import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';
import '../../utils/markdown_utils.dart';
import '../../widgets/fasting/fast_format.dart';
import '../../widgets/home_shell_scope.dart';
import '../bible/bible_home_screen.dart';
import '../calendar/commitment_screen.dart';
import '../calendar/learning_screen.dart';
import '../fasting/fast_screen.dart';
import '../notes/calendar_screen.dart';
import '../notes/note_screen.dart';
import '../prayer/prayer_screen.dart';
import 'home_layout_screen.dart';

/// Inicio: los bloques que elijas, en el orden que elijas.
///
/// RENDIMIENTO: cada bloque es su propio widget y consulta SOLO sus datos;
/// un bloque oculto no consulta nada.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(homeLayoutProvider);
    final visible = [
      for (final s in layout.order)
        if (!layout.hidden.contains(s)) s,
    ];
    return Scaffold(
      appBar: AppBar(
        leading: const DrawerMenuButton(),
        title: const Text('Inicio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Personalizar inicio',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const HomeLayoutScreen())),
          ),
        ],
      ),
      body: visible.isEmpty
          ? Center(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const HomeLayoutScreen())),
                icon: const Icon(Icons.tune),
                label: const Text('Elige qué mostrar en Inicio'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                for (final section in visible)
                  switch (section) {
                    HomeSection.greeting => const _Greeting(),
                    HomeSection.reading => const _ReadingBlock(),
                    HomeSection.lastNote => const _LastNoteBlock(),
                    HomeSection.learning => const _LearningBlock(),
                    HomeSection.commitments => const _CommitmentsBlock(),
                    HomeSection.fast => const _FastBlock(),
                    HomeSection.prayers => const _PrayersBlock(),
                  },
              ],
            ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Buenos días'
        : hour < 19
            ? 'Buenas tardes'
            : 'Buenas noches';
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(greeting, style: theme.textTheme.headlineSmall),
          Text(formatDate(DateTime.now()),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _ReadingBlock extends ConsumerWidget {
  const _ReadingBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = switch (ref.watch(booksProvider)) {
      AsyncData(:final value) => value,
      _ => const <int, Book>{},
    };
    final last = ref.watch(lastReadingProvider);
    return _HomeCard(
      icon: Icons.menu_book_outlined,
      label: 'Continuar leyendo',
      title: last != null && books[last.bookId] != null
          ? '${books[last.bookId]!.name} ${last.chapter}'
          : 'Empieza a leer la Biblia',
      onTap: () => last != null
          ? openChapter(context, last.bookId, last.chapter)
          : HomeShellScope.maybeOf(context)?.selectTab(2),
    );
  }
}

class _LastNoteBlock extends ConsumerWidget {
  const _LastNoteBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final note = switch (ref.watch(latestNoteProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (note == null) return const SizedBox.shrink();
    return _HomeCard(
      icon: Icons.edit_note,
      label: 'Tu última anotación',
      title: note.title.isEmpty ? 'Sin título' : note.title,
      subtitle: markdownToPlainText(note.contentMarkdown),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => NoteScreen(sectionId: note.sectionId, noteId: note.id),
      )),
    );
  }
}

/// "Lo que aprendí hoy": el texto de hoy o una invitación a escribirlo.
class _LearningBlock extends StatelessWidget {
  const _LearningBlock();

  @override
  Widget build(BuildContext context) => _Block(
        title: 'Lo que aprendí hoy',
        action: 'Calendario',
        onAction: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const CalendarScreen())),
        children: [LearningCard(day: dateOnly(DateTime.now()))],
      );
}

class _CommitmentsBlock extends ConsumerWidget {
  const _CommitmentsBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = switch (ref.watch(upcomingCommitmentsProvider)) {
      AsyncData(:final value) => value,
      _ => const <Commitment>[],
    };
    return _Block(
      title: 'Próximos compromisos',
      action: 'Calendario',
      onAction: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const CalendarScreen())),
      children: items.isEmpty
          ? [
              _EmptyRow(
                text: 'No tienes compromisos próximos.',
                action: 'Agregar',
                onAction: () => openCommitmentScreen(context),
              ),
            ]
          : [for (final c in items) CommitmentTile(commitment: c, showDate: true)],
    );
  }
}

class _FastBlock extends ConsumerWidget {
  const _FastBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fasts = switch (ref.watch(fastsProvider)) {
      AsyncData(:final value) => value,
      _ => const <Fast>[],
    };
    final active = fasts.where(fastIsActive).toList();
    if (active.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final fast in active)
          _HomeCard(
            icon: Icons.local_fire_department,
            iconColor: fastColor,
            label: fastStatus(fast),
            title: fast.purpose,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => FastScreen(fastId: fast.id),
            )),
          ),
      ],
    );
  }
}

class _PrayersBlock extends ConsumerWidget {
  const _PrayersBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = switch (ref.watch(prayersProvider(PrayerStatus.pending))) {
      AsyncData(:final value) => value,
      _ => const <PrayerRequest>[],
    };
    return _Block(
      title: 'Oraciones pendientes${pending.isEmpty ? '' : ' (${pending.length})'}',
      action: 'Ver todas',
      onAction: () => HomeShellScope.maybeOf(context)?.selectTab(3),
      children: pending.isEmpty
          ? [const _EmptyRow(text: 'No tienes peticiones pendientes.')]
          : [
              for (final prayer in pending.take(3))
                _HomeCard(
                  icon: Icons.volunteer_activism_outlined,
                  label:
                      'Orando hace ${daysLabel(daysBetween(prayer.createdAt, DateTime.now()))}',
                  title: prayer.title.isEmpty ? 'Sin título' : prayer.title,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PrayerScreen(prayerId: prayer.id),
                  )),
                ),
            ],
    );
  }
}

/// Bloque con título y botón a la derecha.
class _Block extends StatelessWidget {
  const _Block({
    required this.title,
    required this.children,
    this.action,
    this.onAction,
  });

  final String title;
  final List<Widget> children;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              if (action != null)
                TextButton(onPressed: onAction, child: Text(action!)),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ],
      );
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.icon,
    required this.label,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final String title;
  final String? subtitle;
  final Color? iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(icon, color: iconColor ?? scheme.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: iconColor ?? scheme.primary)),
                      const SizedBox(height: 2),
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
