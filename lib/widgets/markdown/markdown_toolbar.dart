import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../theme/highlight_palette.dart';
import '../notes/quote_verse.dart';
import 'inline_format.dart';
import 'markdown_editing_controller.dart';

/// Barra de formato sobre el teclado.
///
/// El botón de marcador cambia la barra por los 6 colores de resaltado
/// (los mismos de la Biblia). Todo ocurre dentro de la misma barra: no se
/// abre ningún menú, así el teclado no se cierra.
class MarkdownToolbar extends ConsumerStatefulWidget {
  const MarkdownToolbar({super.key, required this.controller});

  final MarkdownEditingController controller;

  @override
  ConsumerState<MarkdownToolbar> createState() => _MarkdownToolbarState();
}

class _MarkdownToolbarState extends ConsumerState<MarkdownToolbar> {
  bool _pickingColor = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = widget.controller;

    // TextFieldTapRegion: tocar la barra cuenta como tocar dentro del campo
    // de texto, así el teclado no se cierra al pulsar un botón.
    return TextFieldTapRegion(
      child: Material(
        color: scheme.surfaceContainer,
        child: SafeArea(
          top: false,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            // La barra se actualiza con el cursor: los botones activos
            // (negrita, cursiva, resaltado) se ven marcados.
            // RENDIMIENTO: solo se analiza la línea del cursor.
            child: ListenableBuilder(
              listenable: c,
              builder: (context, _) {
                final active = c.activeStyle;
                return _pickingColor
                    ? _colorRow(theme, active)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _button(Icons.format_bold, 'Negrita', c.toggleBold,
                              active: active.bold),
                          _button(Icons.format_italic, 'Cursiva', c.toggleItalic,
                              active: active.italic),
                          _button(Icons.border_color_outlined, 'Resaltar',
                              () => setState(() => _pickingColor = true),
                              active: active.highlight != null,
                              activeColor: active.highlight == null
                                  ? null
                                  : HighlightPalette.background(
                                      HighlightColor.values
                                              .asNameMap()[active.highlight] ??
                                          HighlightColor.yellow,
                                      theme.brightness)),
                          _button(Icons.menu_book_outlined, 'Citar versículo',
                              () => quoteVerseInto(context, ref, c)),
                          _button(Icons.format_list_bulleted, 'Lista con viñetas',
                              () => c.toggleLineFormat(LineFormat.bullet)),
                          _button(Icons.format_list_numbered, 'Lista numerada',
                              () => c.toggleLineFormat(LineFormat.numbered)),
                          _button(Icons.format_quote, 'Cita',
                              () => c.toggleLineFormat(LineFormat.quote)),
                        ],
                      );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Fila de colores de resaltado (el color actual lleva una marca).
  Widget _colorRow(ThemeData theme, InlineStyle active) {
    final scheme = theme.colorScheme;
    final c = widget.controller;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final color in HighlightColor.values)
          Semantics(
            button: true,
            label: 'Resaltar ${HighlightPalette.label(color)}',
            child: GestureDetector(
              onTap: () {
                c.toggleHighlight(color);
                setState(() => _pickingColor = false);
              },
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: HighlightPalette.background(color, theme.brightness),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active.highlight == color.name
                        ? scheme.primary
                        : scheme.outlineVariant,
                    width: active.highlight == color.name ? 2 : 1,
                  ),
                ),
                child: active.highlight == color.name
                    ? Icon(Icons.check, size: 16, color: scheme.onSurface)
                    : null,
              ),
            ),
          ),
        IconButton(
          icon: const Icon(Icons.format_color_reset_outlined),
          tooltip: 'Quitar resaltado',
          onPressed: () {
            c.toggleHighlight(null);
            setState(() => _pickingColor = false);
          },
        ),
        IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cerrar',
          onPressed: () => setState(() => _pickingColor = false),
        ),
      ],
    );
  }

  Widget _button(IconData icon, String tooltip, VoidCallback onPressed,
      {bool active = false, Color? activeColor}) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      isSelected: active,
      onPressed: onPressed,
      style: active
          ? IconButton.styleFrom(
              backgroundColor: activeColor ?? scheme.secondaryContainer,
              foregroundColor: activeColor != null
                  ? scheme.onSurface
                  : scheme.onSecondaryContainer,
            )
          : null,
    );
  }
}
