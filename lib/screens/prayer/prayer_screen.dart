import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/bible_reference.dart';
import '../../models/enums.dart';
import '../../models/prayer_detail.dart';
import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/document_editor.dart';
import '../../widgets/markdown/markdown_editing_controller.dart';
import '../../widgets/markdown/markdown_view.dart';
import '../../widgets/notes/reference_chips.dart';
import '../../widgets/prayer/answer_sheet.dart';
import '../../widgets/prayer/answered_celebration.dart';
import '../bible/bible_home_screen.dart';

enum _PrayerAction { delete }

/// Ver, crear y editar una petición de oración, y registrar su respuesta.
///
/// Funciona igual que una nota (lectura/edición, guardado automático al
/// salir) y además muestra el estado: pendiente o respondida con fecha
/// y testimonio.
class PrayerScreen extends ConsumerStatefulWidget {
  const PrayerScreen({super.key, this.prayerId});

  /// null = petición nueva.
  final int? prayerId;

  @override
  ConsumerState<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends ConsumerState<PrayerScreen> {
  final _title = TextEditingController();
  final _description = MarkdownEditingController();
  final _descriptionFocus = FocusNode();
  List<BibleReference> _references = [];

  /// Fecha de registro elegida a mano (null = la guardada o "ahora").
  DateTime? _createdAt;

  int? _prayerId;
  PrayerDetail? _saved;
  late bool _loading = widget.prayerId != null;
  late bool _editing = widget.prayerId == null;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prayerId = widget.prayerId;
    // Guardado automático: al escribir y al salir de la app.
    _title.addListener(_scheduleAutosave);
    _description.addListener(_scheduleAutosave);
    _lifecycle = AppLifecycleListener(
      onInactive: _flushAutosave,
      onHide: _flushAutosave,
      onPause: _flushAutosave,
    );
    if (_prayerId != null) _load();
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _lifecycle.dispose();
    _title.dispose();
    _description.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final detail = await ref.read(prayerRepositoryProvider).getPrayer(_prayerId!);
    if (!mounted) return;
    setState(() {
      _saved = detail;
      _loading = false;
      if (detail != null) {
        _title.text = detail.request.title;
        _description.text = detail.request.descriptionMarkdown;
        _references = [...detail.references];
      }
    });
  }

  /// Recarga después de cambiar el estado (el texto no cambia).
  Future<void> _reload() async {
    final detail = await ref.read(prayerRepositoryProvider).getPrayer(_prayerId!);
    if (mounted) setState(() => _saved = detail);
  }

  // ---------------------------------------------------------------------
  // Guardado (mismo esquema que las notas)
  // ---------------------------------------------------------------------

  String get _titleValue => _title.text.trim();
  String get _descriptionValue => _description.text.trimRight();
  bool get _isEmpty =>
      _titleValue.isEmpty && _descriptionValue.trim().isEmpty;

  bool get _hasChanges {
    final saved = _saved;
    if (saved == null) return !_isEmpty;
    return _titleValue != saved.request.title ||
        _descriptionValue != saved.request.descriptionMarkdown ||
        !listEquals(_references, saved.references) ||
        (_createdAt != null && _createdAt != saved.request.createdAt);
  }

  Timer? _autosaveTimer;
  late final AppLifecycleListener _lifecycle;
  Future<bool>? _saveInFlight;
  bool _saveAgain = false;

  /// Guarda 800 ms después de la última tecla.
  /// RENDIMIENTO: escribir rápido no genera una escritura por letra; solo
  /// se guarda cuando haces una pausa, y si nada cambió no toca la base.
  void _scheduleAutosave() {
    if (_loading) return;
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 800), _save);
  }

  /// Al salir de la app (o al bloquear el teléfono) se guarda de inmediato.
  void _flushAutosave() {
    _autosaveTimer?.cancel();
    _save();
  }

  /// Evita dos guardados a la vez (que en una nota nueva crearían dos notas):
  /// si llega otro mientras se guarda, se repite al terminar.
  Future<bool> _save() async {
    final inFlight = _saveInFlight;
    if (inFlight != null) {
      _saveAgain = true;
      return inFlight;
    }
    final future = _saveOnce();
    _saveInFlight = future;
    final ok = await future;
    _saveInFlight = null;
    if (_saveAgain) {
      _saveAgain = false;
      return _save();
    }
    return ok;
  }

  Future<bool> _saveOnce() async {
    if (!_hasChanges) return true;
    if (mounted) setState(() => _saving = true);
    try {
      final repo = ref.read(prayerRepositoryProvider);
      final id = await repo.savePrayer(
        id: _prayerId,
        title: _titleValue,
        description: _descriptionValue,
        references: _references,
        createdAt: _createdAt,
      );
      final detail = await repo.getPrayer(id);
      if (mounted) {
        setState(() {
          _prayerId = id;
          _saved = detail;
        });
      }
      return true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar: $e')),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _handleBack() async {
    var canLeave = await _save();
    if (!canLeave && mounted) {
      canLeave = await showConfirmDialog(
        context,
        title: 'No se pudo guardar',
        message: '¿Salir y descartar los cambios?',
        confirmLabel: 'Descartar',
        destructive: true,
      );
    }
    if (canLeave && mounted) Navigator.of(context).pop();
  }

  Future<void> _finishEditing() async {
    final ok = await _save();
    if (!ok || !mounted) return;
    if (_saved == null) {
      Navigator.of(context).pop(); // petición nueva vacía: no se guarda
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _editing = false);
  }

  void _startEditing() {
    setState(() => _editing = true);
    _description.selection =
        TextSelection.collapsed(offset: _description.text.length);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _descriptionFocus.requestFocus());
  }

  Future<void> _delete() async {
    final id = _prayerId;
    if (id == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Eliminar petición',
      message: 'La petición y su testimonio se eliminarán definitivamente.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(prayerRepositoryProvider).deletePrayer(id);
    if (mounted) Navigator.of(context).pop();
  }

  // ---------------------------------------------------------------------
  // Estado: respondida / pendiente
  // ---------------------------------------------------------------------

  /// Sirve para marcar como respondida y para corregir fecha o testimonio.
  Future<void> _editAnswer() async {
    final request = _saved!.request;
    final result = await showAnswerSheet(
      context,
      createdAt: request.createdAt,
      initialDate: request.answeredAt ?? DateTime.now(),
      initialNote: request.answerNote ?? '',
    );
    if (result == null) return;
    await ref.read(prayerRepositoryProvider).markAnswered(
          request.id,
          answeredAt: result.date,
          note: result.note,
        );
    final wasPending = request.status == PrayerStatus.pending;
    await _reload();
    // Solo al pasar de pendiente a respondida (no al corregir la respuesta).
    if (wasPending && mounted) {
      await showAnsweredCelebration(context,
          days: daysBetween(request.createdAt, result.date));
    }
  }

  Future<void> _markPending() async {
    await ref.read(prayerRepositoryProvider).markPending(_saved!.request.id);
    await _reload();
  }

  // ---------------------------------------------------------------------
  // Interfaz
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Petición'),
          actions: [
            if (_editing)
              IconButton(
                icon: const Icon(Icons.check),
                tooltip: 'Listo',
                onPressed: _saving ? null : _finishEditing,
              ),
            if (_prayerId != null)
              PopupMenuButton<_PrayerAction>(
                onSelected: (action) => switch (action) {
                  _PrayerAction.delete => _delete(),
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _PrayerAction.delete,
                    child: Text('Eliminar'),
                  ),
                ],
              ),
          ],
        ),
        floatingActionButton: !_loading && !_editing
            ? FloatingActionButton(
                onPressed: _startEditing,
                tooltip: 'Editar',
                child: const Icon(Icons.edit_outlined),
              )
            : null,
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _editing
                ? DocumentEditor(
                    title: _title,
                    content: _description,
                    contentFocus: _descriptionFocus,
                    references: _references,
                    onReferencesChanged: (list) {
      setState(() => _references = list);
      _scheduleAutosave();
    },
                    defaultBookId:
                        _references.isNotEmpty ? _references.last.bookId : 1,
                    autofocusTitle: _prayerId == null,
                    contentHint: 'Describe tu petición…',
                    extra: _buildDatePicker(),
                  )
                : _buildReader(),
      ),
    );
  }

  /// Fecha de registro: automática, pero se puede cambiar.
  Widget _buildDatePicker() {
    final current =
        _createdAt ?? _saved?.request.createdAt ?? DateTime.now();
    return Align(
      alignment: Alignment.centerLeft,
      child: ActionChip(
        avatar: const Icon(Icons.event_outlined, size: 18),
        label: Text('Registrada: ${formatDate(current)}'),
        onPressed: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: current,
            firstDate: DateTime(2000),
            // No puede ser posterior a la respuesta ni al día de hoy.
            lastDate: _saved?.request.answeredAt ?? now,
          );
          if (picked == null) return;
          setState(() => _createdAt = DateTime(picked.year, picked.month,
              picked.day, current.hour, current.minute));
          _scheduleAutosave();
        },
      ),
    );
  }

  Widget _buildReader() {
    final theme = Theme.of(context);
    final detail = _saved!;
    final request = detail.request;
    final muted = theme.colorScheme.onSurfaceVariant;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        Text(
          request.title.isEmpty ? 'Sin título' : request.title,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Creada ${formatDateTime(request.createdAt)}',
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        if (detail.references.isNotEmpty) ...[
          const SizedBox(height: 12),
          ReferenceChips(
            references: detail.references,
            onTap: (r) => openChapter(
              context,
              r.bookId,
              r.chapter ?? 1,
              verse: r.verseStart,
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (request.descriptionMarkdown.trim().isEmpty)
          Text(
            'Sin descripción.',
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: muted, fontStyle: FontStyle.italic),
          )
        else
          SelectionArea(child: MarkdownView(request.descriptionMarkdown)),
        const SizedBox(height: 28),
        _StatusCard(
          request: request,
          onMarkAnswered: _editAnswer,
          onEditAnswer: _editAnswer,
          onMarkPending: _markPending,
        ),
      ],
    );
  }
}

/// Tarjeta de estado al final de la petición.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.request,
    required this.onMarkAnswered,
    required this.onEditAnswer,
    required this.onMarkPending,
  });

  final PrayerRequest request;
  final VoidCallback onMarkAnswered;
  final VoidCallback onEditAnswer;
  final VoidCallback onMarkPending;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final answeredAt = request.answeredAt;

    if (request.status == PrayerStatus.pending || answeredAt == null) {
      final days = daysBetween(request.createdAt, DateTime.now());
      return Card.outlined(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.hourglass_empty, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      days == 0
                          ? 'Pendiente · desde hoy'
                          : 'Pendiente · orando hace ${daysLabel(days)}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onMarkAnswered,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Marcar como respondida'),
              ),
            ],
          ),
        ),
      );
    }

    final waited = daysBetween(request.createdAt, answeredAt);
    final note = request.answerNote;
    return Card.filled(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: scheme.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Respondida el ${formatDate(answeredAt)}'
                    '${waited > 0 ? ' · ${daysLabel(waited)} después' : ''}',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: scheme.onSecondaryContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              note ?? 'Sin testimonio registrado.',
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
                color: scheme.onSecondaryContainer,
                fontStyle: note == null ? FontStyle.italic : null,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: onEditAnswer,
                  child: const Text('Editar respuesta'),
                ),
                TextButton(
                  onPressed: onMarkPending,
                  child: const Text('Volver a pendiente'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
