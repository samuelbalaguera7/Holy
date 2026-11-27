import 'package:flutter/material.dart';

import '../../models/enums.dart';
import '../../theme/app_theme.dart';
import '../../theme/highlight_palette.dart';
import '../../utils/markdown_utils.dart';

/// Muestra el Markdown ligero de una nota ya con formato (modo lectura).
class MarkdownView extends StatelessWidget {
  const MarkdownView(this.data, {super.key});

  final String data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Notas y comentarios usan la tipografía de lectura, un poco más pequeña.
    final base = ReadingStyle.of(context)
        .apply(theme.textTheme.bodyLarge!, scale: 0.9);
    // Interlineado fijo: así el resaltado cubre solo la altura de las
    // letras (como un marcador) y no la línea completa.
    final strut = StrutStyle.fromTextStyle(base, forceStrutHeight: true);
    final blocks = parseMarkdownBlocks(data);
    final brightness = theme.brightness;

    TextSpan spans(String text) => TextSpan(
        children: [for (final p in parseInline(text)) _toSpan(p, brightness)]);

    Widget rich(String text, TextStyle style) =>
        Text.rich(spans(text), style: style, strutStyle: strut);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == blocks.length - 1 ? 0 : 12),
            child: switch (blocks[i].type) {
              MdBlockType.paragraph => rich(blocks[i].lines.join('\n'), base),
              MdBlockType.bullet || MdBlockType.numbered => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var j = 0; j < blocks[i].lines.length; j++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 28,
                              child: Text(
                                blocks[i].type == MdBlockType.bullet
                                    ? '•'
                                    : '${blocks[i].start + j}.',
                                style: base,
                              ),
                            ),
                            Expanded(child: rich(blocks[i].lines[j], base)),
                          ],
                        ),
                      ),
                  ],
                ),
              MdBlockType.quote => Container(
                  padding: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: theme.colorScheme.primary, width: 3),
                    ),
                  ),
                  child: rich(blocks[i].lines.join('\n'),
                      base.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ),
            },
          ),
      ],
    );
  }

  /// Texto de una línea con su formato (lo usan también los libros).
  static TextSpan spansFor(String text, Brightness brightness) => TextSpan(
      children: [for (final p in parseInline(text)) _toSpan(p, brightness)]);

  static InlineSpan _toSpan(MdInline part, Brightness brightness) {
    const bold = TextStyle(fontWeight: FontWeight.bold);
    const italic = TextStyle(fontStyle: FontStyle.italic);
    List<InlineSpan> children() =>
        [for (final c in part.children) _toSpan(c, brightness)];
    return switch (part.style) {
      MdInlineStyle.plain => TextSpan(text: part.text),
      MdInlineStyle.boldItalic => TextSpan(text: part.text, style: bold.merge(italic)),
      MdInlineStyle.bold => TextSpan(style: bold, children: children()),
      MdInlineStyle.italic => TextSpan(style: italic, children: children()),
      MdInlineStyle.underline => TextSpan(
          style: const TextStyle(decoration: TextDecoration.underline),
          children: children()),
      MdInlineStyle.highlight => TextSpan(
          style: highlightTextStyle(part.color, brightness),
          children: children()),
    };
  }
}

/// Estilo "marcador": color detrás de las letras, con la altura del texto
/// (no de la línea completa). Lo usan las notas y la Biblia.
TextStyle highlightTextStyle(String? colorName, Brightness brightness) {
  final color = HighlightColor.values.asNameMap()[colorName] ?? HighlightColor.yellow;
  return TextStyle(
    backgroundColor: HighlightPalette.background(color, brightness),
    height: 1.25,
  );
}
