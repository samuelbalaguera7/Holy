import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/enums.dart';
import '../../models/verse_id.dart';
import '../../providers/bible_providers.dart';
import '../../providers/commentary_providers.dart';
import '../../providers/settings_providers.dart';
import '../../providers/marks_providers.dart';
import '../../providers/repository_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../theme/highlight_palette.dart';
import '../../widgets/bible/chapter_grid.dart';
import '../../widgets/bible/verse_tile.dart';
import '../commentary/commentary_screens.dart';
import '../../widgets/share/share_card.dart';
import '../share/share_screen.dart';
import 'verse_panel.dart';

/// Lector de un libro. Se desliza a los lados para cambiar de capítulo.
///
/// PageView.builder solo construye la página visible (y la vecina durante
/// el deslizamiento): cada capítulo se carga de la base cuando se muestra.
class ChapterReaderScreen extends ConsumerStatefulWidget {
  const ChapterReaderScreen({
    super.key,
    required this.bookId,
    required this.chapter,
    this.verse,
  });

  final int bookId;
  final int chapter;

  /// Versículo al que se desplaza al abrir (desde una nota o un favorito).
  final int? verse;

  @override
  ConsumerState<ChapterReaderScreen> createState() =>
      _ChapterReaderScreenState();
}

class _ChapterReaderScreenState extends ConsumerState<ChapterReaderScreen>
    with SingleTickerProviderStateMixin {
  /// Barra superior: 1 = visible, 0 = oculta (modo enfoque).
  late final _bars = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );
  late final _barOffset = Tween(begin: const Offset(0, -1), end: Offset.zero)
      .animate(CurvedAnimation(parent: _bars, curve: Curves.easeOut));

  /// Al bajar se oculta la barra; al subir reaparece.
  bool _onScroll(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (!ref.read(appearanceProvider).focusMode) return false;
    if (n.direction == ScrollDirection.reverse) _bars.reverse();
    if (n.direction == ScrollDirection.forward) _bars.forward();
    return false;
  }

  late final _pages = PageController(initialPage: widget.chapter - 1);
  late int _chapter = widget.chapter;

  @override
  void initState() {
    super.initState();
    // Riverpod no permite modificar un provider mientras se construye la
    // pantalla; por eso se registra la posición después del primer frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _rememberPosition());
  }

  @override
  void dispose() {
    _bars.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _rememberPosition() {
    if (!mounted) return;
    ref.read(lastReadingProvider.notifier).setPosition(widget.bookId, _chapter);
  }

  Future<void> _pickChapter(Book book) async {
    final chapter = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: ChapterGrid(
          chapterCount: book.chapterCount,
          current: _chapter,
          onSelected: (c) => Navigator.pop(context, c),
        ),
      ),
    );
    if (chapter != null) _pages.jumpToPage(chapter - 1);
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(booksProvider);
    return books.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (map) {
        final book = map[widget.bookId]!;
        final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight;
        return Scaffold(
          // RENDIMIENTO: la barra se desliza con una transformación (sin
          // volver a calcular el texto del capítulo).
          body: NotificationListener<UserScrollNotification>(
            onNotification: _onScroll,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pages,
                  itemCount: book.chapterCount,
                  onPageChanged: (i) {
                    setState(() => _chapter = i + 1);
                    _bars.forward(); // al cambiar de capítulo, reaparecen
                    _rememberPosition();
                  },
                  itemBuilder: (context, i) {
                    final chapter = i + 1;
                    final isLast = chapter == book.chapterCount;
                    return ChapterView(
                      key: ValueKey(chapter),
                      book: book,
                      chapter: chapter,
                      topInset: topInset,
                      targetVerse: chapter == widget.chapter ? widget.verse : null,
                      // Al final del último capítulo se ofrece el libro siguiente.
                      nextBook: isLast ? map[book.id + 1] : null,
                    );
                  },
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SlideTransition(
                    position: _barOffset,
                    child: Material(
                      color: Theme.of(context)
                          .colorScheme
                          .surface
                          .withValues(alpha: 0.94),
                      child: AppBar(
                        backgroundColor: Colors.transparent,
                        // Tocar el título abre la cuadrícula de capítulos.
                        title: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _pickChapter(book),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${book.name} $_chapter'),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Un capítulo completo.
///
/// Se usa una columna en vez de ListView.builder porque un capítulo es
/// corto (máximo 176 versículos, Salmo 119) y así se puede desplazar con
/// precisión a un versículo concreto al llegar desde una nota.
class ChapterView extends ConsumerStatefulWidget {
  const ChapterView({
    super.key,
    required this.book,
    required this.chapter,
    this.targetVerse,
    this.nextBook,
    this.topInset = 0,
  });

  /// Espacio bajo la barra superior flotante (modo enfoque).
  final double topInset;

  final Book book;
  final int chapter;
  final int? targetVerse;
  final Book? nextBook;

  @override
  ConsumerState<ChapterView> createState() => _ChapterViewState();
}

class _ChapterViewState extends ConsumerState<ChapterView> {
  final _targetKey = GlobalKey();
  bool _scrolledToTarget = false;

  /// Versículo marcado: el del panel abierto o el destino de un enlace.
  int? _marked;

  ChapterKey get _key => (bookId: widget.book.id, chapter: widget.chapter);

  void _scrollToTarget() {
    final targetContext = _targetKey.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      alignment: 0.15,
      duration: const Duration(milliseconds: 300),
    );
    // Se marca un momento para que el ojo lo encuentre.
    setState(() => _marked = widget.targetVerse);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted && _marked == widget.targetVerse) {
        setState(() => _marked = null);
      }
    });
  }

  /// Versículos seleccionados (modo de selección múltiple).
  final _selection = <int>{};

  bool get _selecting => _selection.isNotEmpty;

  void _toggleSelection(int verse) {
    HapticFeedback.selectionClick();
    setState(() =>
        _selection.contains(verse) ? _selection.remove(verse) : _selection.add(verse));
  }

  List<int> get _selectedIds => [
        for (final v in _selection)
          VerseId.encode(widget.book.id, widget.chapter, v),
      ];

  String get _selectionLabel =>
      '${widget.book.name} ${widget.chapter}:${compressVerseNumbers(_selection.toList())}';

  /// Aplica una acción a todos los seleccionados y sale del modo selección.
  Future<void> _applyToSelection(Future<void> Function(List<int> ids) action,
      String message) async {
    final messenger = ScaffoldMessenger.of(context);
    final label = _selectionLabel;
    await action(_selectedIds);
    if (!mounted) return;
    setState(_selection.clear);
    messenger.showSnackBar(SnackBar(content: Text('$label · $message')));
  }

  Future<void> _copySelection(List<Verse> chapter) async {
    final selected = chapter.where((v) => _selection.contains(v.verse)).toList();
    final text = selected.length == 1
        ? selected.first.content
        : selected.map((v) => '${v.verse} ${v.content}').join(' ');
    await Clipboard.setData(ClipboardData(text: '$text\n— $_selectionLabel (RV1909)'));
  }

  void _shareSelection(List<Verse> chapter) {
    final selected = chapter.where((v) => _selection.contains(v.verse)).toList();
    final text = selected.length == 1
        ? selected.first.content
        : selected.map((v) => '${v.verse} ${v.content}').join(' ');
    final label = _selectionLabel;
    setState(_selection.clear);
    openShareScreen(context, ShareContent(reference: label, verseText: text));
  }

  Future<void> _openPanel(Verse verse) async {
    setState(() => _marked = verse.verse);
    await showVersePanel(context, verse: verse, bookName: widget.book.name);
    if (mounted) setState(() => _marked = null);
  }

  @override
  Widget build(BuildContext context) {
    final verses = ref.watch(chapterVersesProvider(_key));
    final annotated = switch (ref.watch(annotatedVersesProvider(_key))) {
      AsyncData(:final value) => value,
      _ => const <int>{},
    };
    final highlights = switch (ref.watch(chapterHighlightsProvider(_key))) {
      AsyncData(:final value) => value,
      _ => const <int, HighlightColor>{},
    };
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final reading = ReadingStyle.of(context);
    final starts = switch (ref.watch(commentaryStartsProvider(_key))) {
      AsyncData(:final value) => value,
      _ => const <int, int>{},
    };
    final psalmTitle = widget.book.id != 19
        ? null
        : switch (ref.watch(psalmTitlesProvider)) {
            AsyncData(:final value) => value[widget.chapter],
            _ => null,
          };
    final textStyle = reading.apply(theme.textTheme.bodyLarge!);
    final numberStyle = theme.textTheme.labelSmall!.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w600,
      fontSize: reading.fontSize * 0.62,
    );

    return verses.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) {
        if (list.isEmpty) {
          return const Center(child: Text('Este capítulo no tiene texto.'));
        }
        if (widget.targetVerse != null && !_scrolledToTarget) {
          _scrolledToTarget = true;
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _scrollToTarget());
        }

        final next = widget.nextBook;
        final marks = ref.read(verseMarksRepositoryProvider);
        // Atrás con versículos seleccionados = cancelar la selección.
        return PopScope(
          canPop: !_selecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(_selection.clear);
          },
          child: Stack(
          children: [
            SingleChildScrollView(
          padding: EdgeInsets.only(top: widget.topInset + 12, bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (psalmTitle != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 4, 28, 14),
                  child: Text(
                    psalmTitle,
                    textAlign: TextAlign.center,
                    style: reading
                        .apply(theme.textTheme.bodyMedium!, scale: 0.82)
                        .copyWith(
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              for (final verse in list)
                VerseTile(
                  key: verse.verse == widget.targetVerse ? _targetKey : null,
                  verse: verse,
                  hasNotes: annotated.contains(verse.verse),
                  selected: verse.verse == _marked || _selection.contains(verse.verse),
                  textStyle: textStyle,
                  onCommentaryTap: switch (starts[verse.verse]) {
                    final int sectionId => () => openCommentaryChapter(
                        context, widget.book, widget.chapter,
                        sectionId: sectionId),
                    null => null,
                  },
                  numberStyle: numberStyle,
                  highlight: switch (highlights[verse.verse]) {
                    final HighlightColor color =>
                      HighlightPalette.background(color, brightness),
                    null => null,
                  },
                  onTap: () => _selecting
                      ? _toggleSelection(verse.verse)
                      : _openPanel(verse),
                  onLongPress: () => _toggleSelection(verse.verse),
                ),
              if (next != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) =>
                            ChapterReaderScreen(bookId: next.id, chapter: 1),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward),
                    label: Text('Continuar con ${next.name}'),
                  ),
                ),
              // Espacio para que la barra de selección no tape el último versículo.
              if (_selecting) const SizedBox(height: 96),
            ],
          ),
        ),
            if (_selecting)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: SafeArea(
                  top: false,
                  child: _SelectionBar(
                    label: _selectionLabel,
                    onColor: (color) => _applyToSelection(
                        (ids) => marks.setHighlights(ids, color), 'resaltados'),
                    onClearColor: () => _applyToSelection(
                        marks.removeHighlights, 'sin resaltar'),
                    onFavorite: () => _applyToSelection(
                        (ids) => marks.addFavorites(ids), 'en favoritos'),
                    onCopy: () => _applyToSelection(
                        (_) => _copySelection(list), 'copiados'),
                    onShare: () => _shareSelection(list),
                    onCancel: () => setState(_selection.clear),
                  ),
                ),
              ),
          ],
        ),
        );
      },
    );
  }
}

/// Barra flotante del modo de selección: colores, favorito, copiar.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.label,
    required this.onColor,
    required this.onClearColor,
    required this.onFavorite,
    required this.onCopy,
    required this.onShare,
    required this.onCancel,
  });

  final String label;
  final ValueChanged<HighlightColor> onColor;
  final VoidCallback onClearColor;
  final VoidCallback onFavorite;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(color: scheme.primary)),
                ),
                IconButton(
                  icon: const Icon(Icons.star_outline),
                  tooltip: 'Agregar a favoritos',
                  onPressed: onFavorite,
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: 'Copiar',
                  onPressed: onCopy,
                ),
                IconButton(
                  icon: const Icon(Icons.ios_share),
                  tooltip: 'Compartir',
                  onPressed: onShare,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Cancelar selección',
                  onPressed: onCancel,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final color in HighlightColor.values)
                  GestureDetector(
                    onTap: () => onColor(color),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: HighlightPalette.background(color, theme.brightness),
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.format_color_reset_outlined),
                  tooltip: 'Quitar resaltado',
                  onPressed: onClearColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
