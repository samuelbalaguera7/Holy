import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';

/// Panel para iniciar un ayuno:
///   - Con duración: eliges los días y el inicio; el final se calcula solo.
///   - Abierto: lo inicias y más adelante marcas el día en que terminó.
/// En ambos casos se pide el propósito.
Future<void> showNewFastSheet(BuildContext context, {DateTime? initialDate}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _NewFastSheet(initialDate: initialDate ?? DateTime.now()),
  );
}

class _NewFastSheet extends ConsumerStatefulWidget {
  const _NewFastSheet({required this.initialDate});

  final DateTime initialDate;

  @override
  ConsumerState<_NewFastSheet> createState() => _NewFastSheetState();
}

class _NewFastSheetState extends ConsumerState<_NewFastSheet> {
  final _purpose = TextEditingController();
  bool _planned = true;
  late DateTime _start = dateOnly(widget.initialDate);
  int _days = 3;

  @override
  void dispose() {
    _purpose.dispose();
    super.dispose();
  }

  DateTime get _end => DateTime(_start.year, _start.month, _start.day + _days - 1);

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _start = dateOnly(picked));
  }

  Future<void> _create() async {
    final repo = ref.read(fastRepositoryProvider);
    final purpose = _purpose.text.trim();
    if (_planned) {
      await repo.createPlanned(purpose: purpose, start: _start, days: _days);
    } else {
      await repo.createOpen(purpose: purpose, start: _start);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      // Deja espacio para el teclado al escribir el propósito.
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Nuevo ayuno', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                  value: true,
                  icon: Icon(Icons.event_available_outlined),
                  label: Text('Con duración')),
              ButtonSegment(
                  value: false,
                  icon: Icon(Icons.all_inclusive),
                  label: Text('Abierto')),
            ],
            selected: {_planned},
            onSelectionChanged: (s) => setState(() => _planned = s.first),
          ),
          const SizedBox(height: 8),
          Text(
            _planned
                ? 'Elige cuántos días y cuándo empiezas; el día final se marca solo.'
                : 'Empiezas hoy (o el día que elijas) y marcas el final cuando termines.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _purpose,
            autofocus: true,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: '¿Cuál es el propósito de este ayuno?',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('Empieza'),
            subtitle: Text(formatDate(_start)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: _pickStart,
          ),
          if (_planned) ...[
            Row(
              children: [
                const Icon(Icons.timelapse),
                const SizedBox(width: 16),
                const Expanded(child: Text('Días de ayuno')),
                IconButton.outlined(
                  onPressed: _days > 1 ? () => setState(() => _days--) : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 44,
                  child: Text('$_days',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge),
                ),
                IconButton.outlined(
                  onPressed: _days < 90 ? () => setState(() => _days++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Termina'),
              subtitle: Text(formatDate(_end)),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _purpose.text.trim().isEmpty ? null : _create,
            icon: const Icon(Icons.local_fire_department_outlined),
            label: Text(_planned ? 'Programar ayuno' : 'Iniciar ayuno'),
          ),
        ],
      ),
    );
  }
}
