import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../providers/fast_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/fasting/cancel_fast_flow.dart';
import '../../widgets/fasting/fast_format.dart';
import '../../widgets/markdown/markdown_editing_controller.dart';
import '../../widgets/markdown/markdown_toolbar.dart';

/// Detalle de un ayuno: propósito, fechas, estado y notas.
class FastScreen extends ConsumerStatefulWidget {
  const FastScreen({super.key, required this.fastId});

  final int fastId;

  @override
  ConsumerState<FastScreen> createState() => _FastScreenState();
}

class _FastScreenState extends ConsumerState<FastScreen> {
  final _notes = MarkdownEditingController();
  final _notesFocus = FocusNode();
  bool _notesLoaded = false;
  String _savedNotes = '';
  Timer? _autosave;
  late final AppLifecycleListener _lifecycle;

  /// Se toma al iniciar: así se puede guardar incluso al cerrar la pantalla
  /// (Riverpod no permite usar `ref` durante dispose).
  late final _repo = ref.read(fastRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _repo; // inicializa la referencia mientras la pantalla está activa
    _notes.addListener(_scheduleSave);
    _lifecycle = AppLifecycleListener(
      onInactive: _saveNow,
      onHide: _saveNow,
      onPause: _saveNow,
    );
  }

  @override
  void dispose() {
    _saveNow(); // al salir de la pantalla
    _autosave?.cancel();
    _lifecycle.dispose();
    _notes.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  /// Guardado automático 800 ms después de la última tecla.
  void _scheduleSave() {
    if (!_notesLoaded) return;
    _autosave?.cancel();
    _autosave = Timer(const Duration(milliseconds: 800), _saveNow);
  }

  void _saveNow() {
    _autosave?.cancel();
    final text = _notes.text.trimRight();
    if (!_notesLoaded || text == _savedNotes) return; // nada cambió
    _savedNotes = text;
    _repo.updateNotes(widget.fastId, text);
  }

  Future<void> _editPurpose(Fast fast) async {
    final purpose = await showTextInputDialog(
      context,
      title: 'Propósito del ayuno',
      initialValue: fast.purpose,
    );
    if (purpose == null) return;
    await ref.read(fastRepositoryProvider).updatePurpose(fast.id, purpose);
  }

  Future<void> _finish(Fast fast) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: '¿Qué día terminó el ayuno?',
      initialDate: now,
      firstDate: fast.startDate.toLocal(),
      lastDate: now,
    );
    if (picked == null) return;
    await ref.read(fastRepositoryProvider).finish(fast.id, picked);
  }

  /// Tres confirmaciones y, si las acepta, se interrumpe.
  Future<void> _cancel(Fast fast) async {
    final confirmed = await confirmCancelFast(context, ref);
    if (!confirmed || !mounted) return;
    _saveNow();
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await _repo.cancel(fast);
    if (!mounted) return;
    if (deleted) {
      _notesLoaded = false;
      Navigator.of(context).pop();
    }
    messenger.showSnackBar(SnackBar(
      content: Text(deleted
          ? 'El ayuno se canceló (aún no había empezado).'
          : 'Ayuno interrumpido. Quedó registrado hasta hoy.'),
    ));
  }

  Future<void> _delete(Fast fast) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Eliminar ayuno',
      message: 'Se eliminará el registro y sus notas.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _notesLoaded = false; // no guardar notas de un ayuno borrado
    await ref.read(fastRepositoryProvider).delete(fast.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fast = switch (ref.watch(fastProvider(widget.fastId))) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (fast == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // Las notas se cargan una sola vez (después las maneja el editor).
    if (!_notesLoaded) {
      _notes.text = fast.notesMarkdown;
      _savedNotes = fast.notesMarkdown;
      _notesLoaded = true;
    }
    final isOpen = fast.plannedDays == null && fast.endDate == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayuno'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar',
            onPressed: () => _delete(fast),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Card.filled(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.local_fire_department, color: fastColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(fastStatus(fast),
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(color: fastColor)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(fastPeriod(fast),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                        const Divider(height: 24),
                        Text('Propósito', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 4),
                        InkWell(
                          onTap: () => _editPurpose(fast),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(fast.purpose,
                                    style: theme.textTheme.bodyLarge),
                              ),
                              Icon(Icons.edit_outlined,
                                  size: 18, color: scheme.outline),
                            ],
                          ),
                        ),
                        if (fastCanBeCancelled(fast)) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _cancel(fast),
                            icon: const Icon(Icons.do_not_disturb_on_outlined),
                            label: const Text('Interrumpir ayuno'),
                          ),
                        ],
                        if (isOpen && fastCanBeCancelled(fast)) ...[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => _finish(fast),
                            icon: const Icon(Icons.flag_outlined),
                            label: const Text('Terminar ayuno'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Notas', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _notes,
                  focusNode: _notesFocus,
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  minLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  strutStyle: StrutStyle(
                    fontSize: theme.textTheme.bodyLarge?.fontSize,
                    height: 1.5,
                    forceStrutHeight: true,
                  ),
                  decoration: const InputDecoration.collapsed(
                    hintText: 'Escribe cómo va tu ayuno, lo que Dios te habla…',
                  ),
                ),
              ],
            ),
          ),
          // Barra de formato solo mientras escribes en las notas.
          ListenableBuilder(
            listenable: _notesFocus,
            builder: (context, _) => _notesFocus.hasFocus
                ? MarkdownToolbar(controller: _notes)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
