import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../providers/commitment_providers.dart';
import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';
import '../../widgets/dialogs.dart';

/// Opciones de recordatorio: minutos antes (null = sin recordatorio).
const _reminderOptions = <(int?, String)>[
  (null, 'Sin recordatorio'),
  (0, 'A la hora del compromiso'),
  (15, '15 minutos antes'),
  (60, '1 hora antes'),
  (1440, '1 día antes'),
];

/// Abre el formulario de un compromiso (nuevo si [commitment] es null).
void openCommitmentScreen(BuildContext context,
    {Commitment? commitment, DateTime? initialDate}) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) =>
        CommitmentScreen(commitment: commitment, initialDate: initialDate),
  ));
}

class CommitmentScreen extends ConsumerStatefulWidget {
  const CommitmentScreen({super.key, this.commitment, this.initialDate});

  final Commitment? commitment;
  final DateTime? initialDate;

  @override
  ConsumerState<CommitmentScreen> createState() => _CommitmentScreenState();
}

class _CommitmentScreenState extends ConsumerState<CommitmentScreen> {
  late final _title = TextEditingController(text: widget.commitment?.title ?? '');
  late final _notes = TextEditingController(text: widget.commitment?.notes ?? '');
  late DateTime _day = dateOnly(
      widget.commitment?.startsAt ?? widget.initialDate ?? DateTime.now());
  late bool _hasTime = widget.commitment?.hasTime ?? false;
  late TimeOfDay _time = widget.commitment != null && widget.commitment!.hasTime
      ? TimeOfDay.fromDateTime(widget.commitment!.startsAt.toLocal())
      : const TimeOfDay(hour: 9, minute: 0);
  late int? _reminder = widget.commitment == null
      ? 60
      : widget.commitment!.reminderMinutes;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime get _startsAt => _hasTime
      ? DateTime(_day.year, _day.month, _day.day, _time.hour, _time.minute)
      : _day;

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _day = dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final service = ref.read(reminderServiceProvider);
    // El permiso se pide solo si este compromiso tiene recordatorio.
    if (_reminder != null) await service.ensurePermissions();
    final saved = await ref.read(commitmentRepositoryProvider).save(
          id: widget.commitment?.id,
          title: _title.text,
          notes: _notes.text,
          startsAt: _startsAt,
          hasTime: _hasTime,
          reminderMinutes: _reminder,
        );
    await service.schedule(saved);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final c = widget.commitment;
    if (c == null) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Eliminar compromiso',
      message: 'Se eliminará "${c.title}" y su recordatorio.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(reminderServiceProvider).cancel(c.id);
    await ref.read(commitmentRepositoryProvider).delete(c.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reminderAt = _reminder == null
        ? null
        : (_hasTime
                ? _startsAt
                : DateTime(_day.year, _day.month, _day.day, 8))
            .subtract(Duration(minutes: _reminder!));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.commitment == null ? 'Nuevo compromiso' : 'Compromiso'),
        actions: [
          if (widget.commitment != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar',
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          TextField(
            controller: _title,
            autofocus: widget.commitment == null,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.titleLarge,
            decoration: const InputDecoration(
              hintText: 'Ej.: Reunión de oración',
              border: InputBorder.none,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(formatDate(_day)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: _pickDay,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.schedule),
            title: const Text('Hora'),
            subtitle: Text(_hasTime
                ? formatTime(DateTime(2000, 1, 1, _time.hour, _time.minute))
                : 'Todo el día'),
            value: _hasTime,
            onChanged: (v) => setState(() => _hasTime = v),
          ),
          if (_hasTime)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.access_time),
                label: const Text('Cambiar hora'),
              ),
            ),
          const SizedBox(height: 8),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Recordatorio',
              prefixIcon: Icon(Icons.notifications_outlined),
              border: OutlineInputBorder(),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                value: _reminder,
                isExpanded: true,
                isDense: true,
                items: [
                  for (final (minutes, label) in _reminderOptions)
                    DropdownMenuItem(value: minutes, child: Text(label)),
                ],
                onChanged: (v) => setState(() => _reminder = v),
              ),
            ),
          ),
          if (reminderAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                'Te avisaremos el ${formatDate(reminderAt)} a las ${formatTime(reminderAt)}'
                '${_hasTime ? '' : ' (sin hora se usa como referencia las 8:00 a. m.)'}',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Notas (opcional)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _title.text.trim().isEmpty || _saving ? null : _save,
            icon: const Icon(Icons.check),
            label: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
