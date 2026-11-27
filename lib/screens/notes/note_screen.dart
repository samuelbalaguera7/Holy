import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/bible_reference.dart';
import '../../models/note_detail.dart';
import '../../models/section_summary.dart';
import '../../providers/repository_providers.dart';
import '../../services/note_export_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/document_editor.dart';
import '../../widgets/markdown/markdown_editing_controller.dart';
import '../../widgets/markdown/markdown_view.dart';
import '../../widgets/notes/reference_chips.dart';
import '../bible/bible_home_screen.dart';
import '../share/share_screen.dart';
import '../../widgets/share/share_card.dart';

enum _NoteAction { share, delete }

/// Formas de compartir una nota.
enum _ShareKind {
  card(Icons.image_outlined, 'Tarjeta (imagen)',
      'Elige qué partes del mensaje mostrar'),
  pdf(Icons.picture_as_pdf_outlined, 'PDF del devocional completo',
      'Con formato, versículos citados y fecha'),
  holy(Icons.auto_stories_outlined, 'Archivo Holy',
      'Quien lo reciba lo abre en Holy, idéntico');

  const _ShareKind(this.icon, this.title, this.subtitle);
  final IconData icon;
  final String title;
  final String subtitle;
}

/// Ver, crear y editar una nota.
///
/// - Nota nueva: abre directamente en modo edición.
/// - Nota existente: abre en modo lectura (Markdown ya formateado).
/// - Al salir o tocar "Listo" se guarda automáticamente si hubo cambios.
/// - Una nota nueva que se deja vacía no se guarda.
class NoteScreen extends ConsumerStatefulWidget {
  const NoteScreen({
    super.key,
    required this.sectionId,
    this.noteId,
    this.initialReference,
  });

  final int sectionId;

  /// null = nota nueva.
  final int? noteId;

  /// Referencia con la que nace una nota nueva (la usará la Biblia en la
  /// etapa 3: "nueva nota en Juan 3:16").
  final BibleReference? initialReference;

  @override
  ConsumerState<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends ConsumerState<NoteScreen> {
  final _title = TextEditingController();
  final _author = TextEditingController(); // solo notas personales
  final _content = MarkdownEditingController();
  final _contentFocus = FocusNode();
  List<BibleReference> _references = [];

  int? _noteId;
  NoteDetail? _saved; // última versión guardada en la base
  SectionSummary? _section;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  bool _exporting = false; // generando el PDF o el archivo

  @override
  void initState() {
    super.initState();
    _noteId = widget.noteId;
    _editing = widget.noteId == null;
    final initial = widget.initialReference;
    if (initial != null) _references = [initial];
    // Guardado automático: al escribir y al salir de la app.
    _title.addListener(_scheduleAutosave);
    _author.addListener(_scheduleAutosave);
    _content.addListener(_scheduleAutosave);
    _lifecycle = AppLifecycleListener(
      onInactive: _flushAutosave,
      onHide: _flushAutosave,
      onPause: _flushAutosave,
    );
    _load();
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _lifecycle.dispose();
    _title.dispose();
    _author.dispose();
    _content.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(notesRepositoryProvider);
    final section = await repo.getSection(widget.sectionId);
    final id = _noteId;
    final detail = id == null ? null : await repo.getNote(id);
    if (!mounted) return;
    setState(() {
      _section = section;
      _saved = detail;
      _loading = false;
      if (detail != null) {
        _title.text = detail.note.title;
        _author.text = detail.note.author;
        _content.text = detail.note.contentMarkdown;
        _references = [...detail.references];
      }
    });
  }

  // ---------------------------------------------------------------------
  // Guardado
  // ---------------------------------------------------------------------

  bool get _isBookSection => _section?.isBookSection ?? false;

  /// En secciones de libros el título lo forman las referencias
  /// ("Juan 3:16-18; Romanos 5:8"); en las personalizadas lo escribe el usuario.
  String get _titleValue {
    if (!_isBookSection) return _title.text.trim();
    final books = switch (ref.read(booksProvider)) {
      AsyncData(:final value) => value,
      _ => const <int, Book>{},
    };
    if (_references.isEmpty) return _section?.name ?? '';
    return _references
        .map((r) => r.format(books[r.bookId]?.name ?? _section?.name ?? ''))
        .join('; ');
  }
  /// Autor del mensaje: solo en notas personales.
  String get _authorValue => _isBookSection ? '' : _author.text.trim();
  String get _contentValue => _content.text.trimRight();
  bool get _isEmpty =>
      (_isBookSection || _titleValue.isEmpty) && _contentValue.trim().isEmpty;

  bool get _hasChanges {
    final saved = _saved;
    if (saved == null) return !_isEmpty;
    return _titleValue != saved.note.title ||
        _authorValue != saved.note.author ||
        _contentValue != saved.note.contentMarkdown ||
        !listEquals(_references, saved.references);
  }

  /// Guarda si hay cambios. Devuelve false solo si ocurrió un error.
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
      final repo = ref.read(notesRepositoryProvider);
      final id = await repo.saveNote(
        noteId: _noteId,
        sectionId: widget.sectionId,
        title: _titleValue,
        author: _authorValue,
        content: _contentValue,
        references: _references,
      );
      final detail = await repo.getNote(id);
      if (mounted) {
        setState(() {
          _noteId = id;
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

  /// Al salir: guarda; si falla, pregunta antes de perder los cambios.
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

  /// Botón "Listo": guarda y pasa a modo lectura.
  Future<void> _finishEditing() async {
    final ok = await _save();
    if (!ok || !mounted) return;
    if (_saved == null) {
      // Nota nueva que quedó vacía: no hay nada que mostrar.
      Navigator.of(context).pop();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _editing = false);
  }

  void _startEditing() {
    setState(() => _editing = true);
    _content.selection = TextSelection.collapsed(offset: _content.text.length);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _contentFocus.requestFocus());
  }

  /// Compartir: tarjeta (imagen), PDF completo o archivo para abrir en Holy.
  Future<void> _share() async {
    await _save(); // comparte la versión más reciente
    final detail = _saved;
    if (detail == null || !mounted) return;
    final kind = await showModalBottomSheet<_ShareKind>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final k in _ShareKind.values)
              ListTile(
                leading: Icon(k.icon),
                title: Text(k.title),
                subtitle: Text(k.subtitle),
                onTap: () => Navigator.pop(context, k),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;
    final books = switch (ref.read(booksProvider)) {
      AsyncData(:final value) => value,
      _ => const <int, Book>{},
    };
    String label(BibleReference r) => r.format(books[r.bookId]?.name ?? '');

    final messenger = ScaffoldMessenger.of(context);
    try {
      switch (kind) {
        case _ShareKind.card:
          // Solo el primer pasaje: la tarjeta tiene espacio limitado.
          final first = await _loadPassages(detail.references, label, max: 1);
          if (!mounted) return;
          openShareScreen(
            context,
            ShareContent(
              // Notas personales: la tarjeta lleva el título del mensaje.
              // Notas de versículos: la referencia bíblica (como antes).
              reference: !_isBookSection && detail.note.title.trim().isNotEmpty
                  ? detail.note.title.trim()
                  : detail.references.map(label).join('; '),
              // Debajo del título, el autor (sin la palabra "autor").
              subtitle: !_isBookSection && detail.note.author.trim().isNotEmpty
                  ? detail.note.author.trim()
                  : null,
              verseText: first.isEmpty ? null : first.first.text,
              noteMarkdown: detail.note.contentMarkdown,
              date: formatDate(detail.note.createdAt),
            ),
          );
        case _ShareKind.pdf:
          setState(() => _exporting = true);
          final passages = await _loadPassages(detail.references, label);
          await NoteExportService.sharePdf(_export(detail, label, passages));
        case _ShareKind.holy:
          setState(() => _exporting = true);
          await NoteExportService.shareHolyFile(_export(detail, label, const []));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo compartir: $e')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  NoteExport _export(NoteDetail detail, String Function(BibleReference) label,
          List<PassageText> passages) =>
      NoteExport(
        // En secciones de libros el título son las referencias: el
        // archivo lo deja vacío para que Holy lo vuelva a formar.
        title: _isBookSection ? '' : detail.note.title,
        author: _isBookSection ? '' : detail.note.author.trim(),
        markdown: detail.note.contentMarkdown,
        references: detail.references,
        referenceLabels: detail.references.map(label).toList(),
        createdAt: detail.note.createdAt,
        sectionName: _isBookSection ? null : _section?.name,
        passages: passages,
      );

  /// Texto bíblico de las referencias que indican versículos.
  /// RENDIMIENTO: una consulta por capítulo (usa el índice), con tope de
  /// pasajes y de versículos para que un rango enorme no infle el PDF.
  Future<List<PassageText>> _loadPassages(List<BibleReference> refs,
      String Function(BibleReference) label,
      {int max = 6}) async {
    final bible = ref.read(bibleRepositoryProvider);
    final result = <PassageText>[];
    for (final r in refs) {
      if (result.length >= max) break;
      final chapter = r.chapter;
      final start = r.verseStart;
      if (chapter == null || start == null) continue;
      final end = r.verseEnd ?? start;
      final verses = await bible.getChapter(r.bookId, chapter);
      final picked = verses
          .where((v) => v.verse >= start && v.verse <= end)
          .take(30)
          .toList();
      if (picked.isEmpty) continue;
      result.add(PassageText(
        label(r),
        picked.length == 1
            ? picked.first.content
            : picked.map((v) => '${v.verse} ${v.content}').join(' '),
      ));
    }
    return result;
  }

  Future<void> _delete() async {
    final id = _noteId;
    if (id == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Eliminar nota',
      message: 'La nota se eliminará definitivamente.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(notesRepositoryProvider).deleteNote(id);
    // Navigator.pop cierra la pantalla sin pasar por el guardado de PopScope.
    if (mounted) Navigator.of(context).pop();
  }

  // ---------------------------------------------------------------------
  // Interfaz
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Interceptamos "atrás" para guardar antes de salir.
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_section?.name ?? ''),
          bottom: _exporting
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(3),
                  child: LinearProgressIndicator(minHeight: 3),
                )
              : null,
          actions: [
            if (_editing)
              IconButton(
                icon: const Icon(Icons.check),
                tooltip: 'Listo',
                onPressed: _saving ? null : _finishEditing,
              ),
            if (_noteId != null)
              // onSelected se ejecuta cuando el menú ya se cerró; así el
              // diálogo de confirmación no se cierra por accidente.
              PopupMenuButton<_NoteAction>(
                onSelected: (action) => switch (action) {
                  _NoteAction.share => _exporting ? null : _share(),
                  _NoteAction.delete => _delete(),
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _NoteAction.share,
                    child: Text('Compartir'),
                  ),
                  PopupMenuItem(
                    value: _NoteAction.delete,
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
                ? _buildEditor()
                : _buildReader(),
      ),
    );
  }

  Widget _buildReader() {
    final theme = Theme.of(context);
    final detail = _saved!;
    final note = detail.note;
    final wasEdited = note.updatedAt.difference(note.createdAt).inMinutes >= 1;
    final muted = theme.colorScheme.onSurfaceVariant;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        Text(
          note.title.isEmpty ? 'Sin título' : note.title,
          style: theme.textTheme.headlineSmall,
        ),
        if (!_isBookSection && note.author.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(note.author.trim(),
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.primary)),
        ],
        const SizedBox(height: 6),
        Text(
          [
            'Creada ${formatDateTime(note.createdAt)}',
            if (wasEdited) 'editada ${formatDateTime(note.updatedAt)}',
          ].join(' · '),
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
        if (note.contentMarkdown.trim().isEmpty)
          Text(
            'Esta nota no tiene contenido.',
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: muted, fontStyle: FontStyle.italic),
          )
        else
          // SelectionArea permite seleccionar y copiar el texto.
          SelectionArea(child: MarkdownView(note.contentMarkdown)),
      ],
    );
  }

  Widget _buildEditor() {
    // Libro sugerido al agregar una referencia: el de la sección, o el de
    // la última referencia, o Génesis.
    final defaultBook = _section?.bookId ??
        (_references.isNotEmpty ? _references.last.bookId : 1);
    return DocumentEditor(
      title: _title,
      author: _isBookSection ? null : _author,
      content: _content,
      contentFocus: _contentFocus,
      references: _references,
      onReferencesChanged: (list) {
      setState(() => _references = list);
      _scheduleAutosave();
    },
      defaultBookId: defaultBook,
      autofocusTitle: _noteId == null,
      showTitle: !_isBookSection,
      contentHint: 'Escribe tu devocional…',
    );
  }
}
