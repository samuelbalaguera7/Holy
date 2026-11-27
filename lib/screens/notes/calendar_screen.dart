import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../providers/commitment_providers.dart';
import '../../providers/fast_providers.dart';
import '../../providers/learning_providers.dart';
import '../../providers/notes_providers.dart';
import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';
import '../../widgets/fasting/fast_format.dart';
import '../../widgets/fasting/new_fast_sheet.dart';
import '../calendar/commitment_screen.dart';
import '../calendar/learning_screen.dart';
import '../fasting/fast_screen.dart';
import 'note_screen.dart';

const _monthNames = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio',
  'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];

/// Color de los compromisos en el calendario.
const commitmentColor = Color(0xFF3F8E9E);

/// Calendario: devocionales, ayunos y compromisos. Debajo se muestra solo
/// lo del día seleccionado.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late int _selectedDay = DateTime.now().day;

  DateTime get _selectedDate => DateTime(_month.year, _month.month, _selectedDay);

  void _changeMonth(int delta) => setState(() {
        _month = DateTime(_month.year, _month.month + delta);
        _selectedDay = 1;
      });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // RENDIMIENTO: una consulta por mes para notas y compromisos, y una para
    // los ayunos (son pocos); los días se agrupan en memoria.
    final notes = switch (ref.watch(monthNotesProvider(_month))) {
      AsyncData(:final value) => value,
      _ => const <Note>[],
    };
    final fasts = switch (ref.watch(fastsProvider)) {
      AsyncData(:final value) => value,
      _ => const <Fast>[],
    };
    final commitments = switch (ref.watch(monthCommitmentsProvider(_month))) {
      AsyncData(:final value) => value,
      _ => const <Commitment>[],
    };
    final learningDays = switch (ref.watch(monthLearningDaysProvider(_month))) {
      AsyncData(:final value) => value,
      _ => const <int>{},
    };

    final fastDays = fastDaysInMonth(fasts, _month);
    final notesByDay = <int, List<Note>>{};
    for (final n in notes) {
      (notesByDay[n.createdAt.toLocal().day] ??= []).add(n);
    }
    final commitmentsByDay = <int, List<Commitment>>{};
    for (final c in commitments) {
      (commitmentsByDay[c.startsAt.toLocal().day] ??= []).add(c);
    }

    final now = DateTime.now();
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = DateTime(_month.year, _month.month).weekday - 1; // lunes = 0
    final dayNotes = notesByDay[_selectedDay] ?? const <Note>[];
    final dayCommitments = commitmentsByDay[_selectedDay] ?? const <Commitment>[];
    final dayFasts = fasts.where((f) => fastCoversDay(f, _selectedDate)).toList();
    final dayLabel =
        '$_selectedDay de ${_monthNames[_month.month - 1].toLowerCase()}';

    return Scaffold(
      appBar: AppBar(title: const Text('Calendario')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Row(
            children: [
              IconButton(
                  onPressed: () => _changeMonth(-1),
                  icon: const Icon(Icons.chevron_left)),
              Expanded(
                child: Text('${_monthNames[_month.month - 1]} ${_month.year}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium),
              ),
              IconButton(
                  onPressed: () => _changeMonth(1),
                  icon: const Icon(Icons.chevron_right)),
            ],
          ),
          // Leyenda
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            children: [
              _Legend(
                  marker: CircleAvatar(radius: 5, backgroundColor: scheme.primary),
                  label: 'Devocional'),
              _Legend(
                  marker: Container(
                      width: 14,
                      height: 4,
                      decoration: BoxDecoration(
                          color: fastColor, borderRadius: BorderRadius.circular(2))),
                  label: 'Ayuno'),
              const _Legend(
                  marker: CircleAvatar(radius: 4, backgroundColor: commitmentColor),
                  label: 'Compromiso'),
              const _Legend(
                  marker: Icon(Icons.lightbulb, size: 12, color: learningColor),
                  label: 'Aprendí'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in const ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
                Expanded(
                  child: Text(d,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < offset; i++) const SizedBox.shrink(),
              for (var day = 1; day <= daysInMonth; day++)
                _DayCell(
                  day: day,
                  count: notesByDay[day]?.length ?? 0,
                  fasting: fastDays.contains(day),
                  hasCommitment: commitmentsByDay.containsKey(day),
                  hasLearning: learningDays.contains(day),
                  selected: day == _selectedDay,
                  today: now.year == _month.year &&
                      now.month == _month.month &&
                      now.day == day,
                  onTap: () => setState(() => _selectedDay = day),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(dayLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),

          // --- Lo que aprendí ese día
          const _SectionHeader(title: 'Lo que aprendí'),
          LearningCard(day: _selectedDate),

          // --- Compromisos del día
          _SectionHeader(
            title: 'Compromisos',
            action: 'Nuevo',
            icon: Icons.add_alarm_outlined,
            onAction: () =>
                openCommitmentScreen(context, initialDate: _selectedDate),
          ),
          if (dayCommitments.isEmpty)
            const _EmptyLine('Sin compromisos este día.')
          else
            for (final c in dayCommitments) CommitmentTile(commitment: c),

          // --- Ayunos de este día (solo los que lo incluyen)
          _SectionHeader(
            title: 'Ayunos',
            action: 'Nuevo',
            icon: Icons.local_fire_department_outlined,
            onAction: () => showNewFastSheet(context, initialDate: _selectedDate),
          ),
          if (dayFasts.isEmpty)
            const _EmptyLine('No hay ayunos en este día.')
          else
            for (final fast in dayFasts)
              Card.outlined(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    fastIsActive(fast)
                        ? Icons.local_fire_department
                        : Icons.local_fire_department_outlined,
                    color: fastColor,
                  ),
                  title: Text(fast.purpose,
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${fastStatus(fast)}\n${fastPeriod(fast)}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => FastScreen(fastId: fast.id),
                  )),
                ),
              ),

          // --- Devocionales del día
          const _SectionHeader(title: 'Devocionales'),
          if (dayNotes.isEmpty)
            const _EmptyLine('No escribiste notas este día.')
          else
            for (final note in dayNotes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(note.title.isEmpty ? 'Sin título' : note.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      NoteScreen(sectionId: note.sectionId, noteId: note.id),
                )),
              ),
        ],
      ),
    );
  }
}

/// Un compromiso en una lista: casilla de hecho, título, hora y aviso.
/// Lo usan el calendario y la pantalla de Inicio.
class CommitmentTile extends ConsumerWidget {
  const CommitmentTile({super.key, required this.commitment, this.showDate = false});

  final Commitment commitment;
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = commitment;
    final theme = Theme.of(context);
    final start = c.startsAt.toLocal();
    final when = [
      if (showDate) formatDate(start),
      c.hasTime ? formatTime(start) : 'Todo el día',
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: c.isDone,
        onChanged: (v) async {
          final done = v ?? false;
          final repo = ref.read(commitmentRepositoryProvider);
          final service = ref.read(reminderServiceProvider);
          await repo.setDone(c.id, done);
          // Hecho = ya no hace falta el aviso; desmarcado = vuelve a programarse.
          if (done) {
            await service.cancel(c.id);
          } else {
            final updated = await repo.get(c.id);
            if (updated != null) await service.schedule(updated);
          }
        },
      ),
      title: Text(
        c.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: c.isDone
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant)
            : null,
      ),
      subtitle: Text(when),
      trailing: c.reminderMinutes != null && !c.isDone
          ? const Icon(Icons.notifications_active_outlined,
              size: 18, color: commitmentColor)
          : null,
      onTap: () => openCommitmentScreen(context, commitment: c),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.icon, this.onAction});

  final String title;
  final String? action;
  final IconData? icon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: theme.colorScheme.primary)),
          ),
          if (action != null)
            TextButton.icon(
              onPressed: onAction,
              icon: Icon(icon, size: 18),
              label: Text(action!),
            ),
        ],
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(text,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.marker, required this.label});

  final Widget marker;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          marker,
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      );
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.count,
    required this.selected,
    required this.today,
    required this.onTap,
    this.fasting = false,
    this.hasCommitment = false,
    this.hasLearning = false,
  });

  final int day;

  /// Notas de ese día: más notas = color más intenso.
  final int count;

  /// Día dentro de un ayuno: barra naranja bajo el número.
  final bool fasting;

  /// Día con compromisos: punto en la esquina.
  final bool hasCommitment;

  /// Día con "Lo que aprendí": bombillo en la esquina izquierda.
  final bool hasLearning;
  final bool selected;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = count == 0
        ? null
        : scheme.primary.withValues(alpha: (0.25 + count * 0.18).clamp(0.25, 0.9));
    return Padding(
      padding: const EdgeInsets.all(3),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fill,
                  border: selected
                      ? Border.all(color: scheme.primary, width: 2)
                      : today
                          ? Border.all(color: scheme.outline)
                          : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$day',
                        style: TextStyle(
                          fontWeight: today || count > 0 || fasting
                              ? FontWeight.w600
                              : null,
                          color: count > 0 ? scheme.onPrimary : scheme.onSurface,
                        )),
                    if (fasting)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 14,
                        height: 3,
                        decoration: BoxDecoration(
                          color: fastColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (hasLearning)
              const Positioned(
                top: 0,
                left: 0,
                child: Icon(Icons.lightbulb, size: 11, color: learningColor),
              ),
            if (hasCommitment)
              const Positioned(
                top: 2,
                right: 2,
                child: CircleAvatar(radius: 3.5, backgroundColor: commitmentColor),
              ),
          ],
        ),
      ),
    );
  }
}
