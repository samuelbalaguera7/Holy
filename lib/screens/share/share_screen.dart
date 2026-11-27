import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../providers/settings_providers.dart';
import '../../theme/app_fonts.dart';
import '../../theme/app_styles.dart';
import '../../utils/markdown_utils.dart';
import '../../widgets/share/share_card.dart';

/// Abre la pantalla para compartir un versículo o una nota como imagen.
void openShareScreen(BuildContext context, ShareContent content) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => ShareScreen(content: content),
  ));
}

/// Vista previa de la tarjeta, con diseño y tema a elegir.
///
/// RENDIMIENTO: la vista previa es un widget normal (cambiar de diseño o de
/// tema solo vuelve a dibujarla). La imagen PNG se genera una sola vez, al
/// tocar "Compartir".
class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key, required this.content});

  final ShareContent content;

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  final _cardKey = GlobalKey();
  late ShareDesign _design =
      widget.content.isNote ? ShareDesign.note : ShareDesign.glow;

  /// null = el tema que está usando la app.
  String? _styleId;
  bool _sharing = false;

  // --- Solo notas: qué partes del mensaje van en la tarjeta ---

  /// Líneas con texto de la nota (cada una se puede incluir o no).
  late final List<String> _lines = [
    for (final l in (widget.content.noteMarkdown ?? '').split('\n'))
      if (l.trim().isNotEmpty) l,
  ];
  late Set<int> _selected = {for (var i = 0; i < _lines.length; i++) i};
  bool _withVerse = true;

  /// Lo que dibuja la tarjeta, con las partes elegidas.
  ShareContent get _content {
    final c = widget.content;
    if (!c.isNote) return c;
    final picked = [
      for (var i = 0; i < _lines.length; i++)
        if (_selected.contains(i)) _lines[i],
    ];
    return ShareContent(
      reference: c.reference,
      subtitle: c.subtitle,
      verseText: _withVerse ? c.verseText : null,
      noteMarkdown: picked.join('\n'),
      date: c.date,
    );
  }

  Future<void> _pickParts() async {
    final result = await showModalBottomSheet<Set<int>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PartsSheet(lines: _lines, selected: _selected),
    );
    if (result != null && mounted) setState(() => _selected = result);
  }

  /// El estilo que la app tiene puesto ahora mismo.
  AppStyle _currentStyle(AppearanceSettings s) {
    if (s.styleId == AppStyles.customId) return s.customStyle;
    if (s.styleId == AppStyles.auto) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark
          ? AppStyles.holy
          : AppStyles.crema;
    }
    return AppStyles.byId(s.styleId);
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final boundary =
          _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      // 360×640 a 3× = 1080×1920 px (historia de Instagram / WhatsApp).
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) return;
      await SharePlus.instance.share(ShareParams(
        files: [
          XFile.fromData(bytes.buffer.asUint8List(),
              name: 'holy.png', mimeType: 'image/png'),
        ],
        // share_plus rechaza un texto vacío ("text provided, but cannot be
        // empty"): las notas personales sin referencias fallaban por eso.
        text: widget.content.reference.trim().isEmpty
            ? null
            : widget.content.reference,
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo compartir: $e')));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(appearanceProvider);
    final current = _currentStyle(settings);
    final style = _styleId == null ? current : AppStyles.byId(_styleId!);
    final designs = widget.content.isNote
        ? const [ShareDesign.note]
        : const [ShareDesign.glow, ShareDesign.page];

    return Scaffold(
      appBar: AppBar(title: const Text('Compartir')),
      body: SafeArea(
        child: Column(
          children: [
            // Vista previa a escala: la tarjeta real mide 360×640.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: FittedBox(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: RepaintBoundary(
                      key: _cardKey,
                      child: ShareCard(
                        content: _content,
                        design: _design,
                        style: style,
                        readingFont: AppFonts.familyOf(settings.readingFont),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.content.isNote && _lines.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.checklist, size: 18),
                      label: Text(_selected.length == _lines.length
                          ? 'Todo el mensaje'
                          : 'Partes: ${_selected.length} de ${_lines.length}'),
                      onPressed: _pickParts,
                    ),
                    if (widget.content.verseText != null)
                      FilterChip(
                        label: const Text('Versículo'),
                        selected: _withVerse,
                        onSelected: (v) => setState(() => _withVerse = v),
                      ),
                  ],
                ),
              ),
            if (designs.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<ShareDesign>(
                  segments: [
                    for (final d in designs)
                      ButtonSegment(value: d, label: Text(d.label)),
                  ],
                  selected: {_design},
                  onSelectionChanged: (s) => setState(() => _design = s.first),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _StyleDot(
                    style: current,
                    label: 'Actual',
                    selected: _styleId == null,
                    onTap: () => setState(() => _styleId = null),
                  ),
                  for (final s in AppStyles.all)
                    _StyleDot(
                      style: s,
                      label: s.name,
                      selected: _styleId == s.id,
                      onTap: () => setState(() => _styleId = s.id),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _sharing ? null : _share,
                  icon: _sharing
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: theme.colorScheme.onPrimary))
                      : const Icon(Icons.ios_share),
                  label: const Text('Compartir'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Muestra de un estilo en el selector de tema.
class _StyleDot extends StatelessWidget {
  const _StyleDot({
    required this.style,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppStyle style;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Semantics(
        button: true,
        selected: selected,
        label: 'Tema $label',
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                      colors: [style.backgroundCenter, style.backgroundEdge]),
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: Center(
                  child: CircleAvatar(radius: 6, backgroundColor: style.accent),
                ),
              ),
              const SizedBox(height: 4),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lista de las partes de la nota para elegir cuáles van en la tarjeta.
class _PartsSheet extends StatefulWidget {
  const _PartsSheet({required this.lines, required this.selected});

  final List<String> lines;
  final Set<int> selected;

  @override
  State<_PartsSheet> createState() => _PartsSheetState();
}

class _PartsSheetState extends State<_PartsSheet> {
  late final Set<int> _selected = {...widget.selected};

  /// Texto sin marcas (las partes se ven limpias, sin ** ni ==).
  late final List<String> _preview = [
    for (final l in widget.lines) markdownToPlainText(l),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = _selected.length == widget.lines.length;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('¿Qué partes compartir?',
                        style: theme.textTheme.titleMedium),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      if (all) {
                        _selected.clear();
                      } else {
                        _selected.addAll(
                            List.generate(widget.lines.length, (i) => i));
                      }
                    }),
                    child: Text(all ? 'Ninguna' : 'Todas'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: widget.lines.length,
                itemBuilder: (context, i) => CheckboxListTile(
                  value: _selected.contains(i),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    _preview[i],
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onChanged: (v) => setState(
                      () => v == true ? _selected.add(i) : _selected.remove(i)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selected.isEmpty
                      ? null
                      : () => Navigator.pop(context, _selected),
                  child: Text(_selected.isEmpty
                      ? 'Elige al menos una parte'
                      : 'Listo'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
