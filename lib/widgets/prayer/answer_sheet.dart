import 'package:flutter/material.dart';

import '../../utils/formatters.dart';

/// Resultado del panel "Oración respondida".
typedef AnswerResult = ({DateTime date, String note});

/// Pide la fecha de respuesta (hoy por defecto, editable) y el testimonio.
/// Devuelve null si se cancela.
Future<AnswerResult?> showAnswerSheet(
  BuildContext context, {
  required DateTime createdAt,
  required DateTime initialDate,
  String initialNote = '',
}) {
  return showModalBottomSheet<AnswerResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _AnswerSheet(
      createdAt: createdAt,
      initialDate: initialDate,
      initialNote: initialNote,
    ),
  );
}

class _AnswerSheet extends StatefulWidget {
  const _AnswerSheet({
    required this.createdAt,
    required this.initialDate,
    required this.initialNote,
  });

  final DateTime createdAt;
  final DateTime initialDate;
  final String initialNote;

  @override
  State<_AnswerSheet> createState() => _AnswerSheetState();
}

class _AnswerSheetState extends State<_AnswerSheet> {
  late DateTime _date = widget.initialDate;
  late final _note = TextEditingController(text: widget.initialNote);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      // No puede responderse antes de haberse pedido ni en el futuro.
      firstDate: DateUtils.dateOnly(widget.createdAt),
      lastDate: now,
    );
    if (picked == null) return;
    // Si eligió hoy, se guarda la hora actual; si no, el día elegido.
    setState(() => _date = DateUtils.isSameDay(picked, now) ? now : picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      // Deja espacio para el teclado al escribir el testimonio.
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Oración respondida', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_available),
            title: const Text('Fecha de respuesta'),
            subtitle: Text(formatDate(_date)),
            trailing: const Icon(Icons.edit_calendar_outlined),
            onTap: _pickDate,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            minLines: 4,
            maxLines: 10,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Testimonio (opcional)',
              hintText: '¿Cómo respondió Dios esta oración?',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, (date: _date, note: _note.text.trim())),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
