import 'package:flutter/material.dart';

import '../../theme/app_styles.dart';
import '../markdown/inline_format.dart';
import '../markdown/markdown_view.dart';

/// Lo que se comparte: un versículo (o pasaje) o una nota.
class ShareContent {
  const ShareContent({
    required this.reference,
    this.subtitle,
    this.verseText,
    this.noteMarkdown,
    this.date,
  });

  /// "Juan 3:16-18" (o el título de una nota personal).
  final String reference;

  /// Línea bajo el título (el autor de una nota personal), mismo estilo.
  final String? subtitle;

  /// Texto bíblico (en una nota: el versículo citado, opcional).
  final String? verseText;

  /// Contenido de la nota (Markdown). null = se comparte un versículo.
  final String? noteMarkdown;

  /// Fecha de la nota ("7 oct 2026").
  final String? date;

  bool get isNote => noteMarkdown != null;
}

/// Diseños disponibles.
enum ShareDesign {
  glow('Resplandor'),
  page('Página'),
  note('Nota');

  const ShareDesign(this.label);
  final String label;
}

/// Tarjeta para compartir, formato historia (9:16).
///
/// Se dibuja a 360×640 y se exporta a 3× (1080×1920 px), el tamaño de
/// las historias de Instagram y WhatsApp.
class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.content,
    required this.design,
    required this.style,
    this.readingFont,
  });

  static const size = Size(360, 640);

  final ShareContent content;
  final ShareDesign design;
  final AppStyle style;
  final String? readingFont;

  /// Los textos largos se recortan para que siempre quepan en la tarjeta.
  static String _clip(String text, int max) {
    if (text.length <= max) return text;
    final cut = text.lastIndexOf(' ', max);
    return '${text.substring(0, cut > 0 ? cut : max)}…';
  }

  /// Recorta una nota sin partir sus marcas: se cuentan solo las letras
  /// visibles y la última línea se vuelve a escribir con marcas completas
  /// (antes un corte a la mitad dejaba "**" o "==" a la vista).
  static String _clipMarkdown(String markdown, int max) {
    if (markdown.length <= max) return markdown;
    final out = <String>[];
    var budget = max;
    for (final line in markdown.split('\n')) {
      final parsed = parseInlineLine(line);
      final n = parsed.chars.length;
      if (n <= budget) {
        out.add(line);
        budget -= n;
        continue;
      }
      // Cortar en el último espacio antes del límite.
      var cut = budget;
      while (cut > 0 && !isBlankChar(parsed.chars[cut - 1].char)) {
        cut--;
      }
      if (cut == 0) cut = budget;
      final kept = [
        for (final c in parsed.chars.take(cut)) (c.char, c.style),
      ];
      if (kept.isNotEmpty) {
        out.add('${serializeInlineLine(parsed.prefix, kept).trimRight()}…');
      }
      break;
    }
    return out.join('\n');
  }

  TextStyle get _reading => TextStyle(fontFamily: readingFont, color: style.text);

  TextStyle get _label => TextStyle(
        color: style.accent,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.25),
            radius: 1.15,
            colors: [style.backgroundCenter, style.backgroundEdge],
          ),
        ),
        child: switch (design) {
          ShareDesign.glow => _glow(),
          ShareDesign.page => _page(),
          ShareDesign.note => _note(context),
        },
      ),
    );
  }

  Widget _brand({double opacity = 0.75}) => Opacity(
        opacity: opacity,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset('assets/data/holy_logo.png', width: 20, height: 20),
            ),
            const SizedBox(width: 8),
            Text('HOLY',
                style: TextStyle(
                    color: style.text,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.4)),
          ],
        ),
      );

  /// A · Resplandor: el versículo centrado con un brillo suave detrás y la
  /// referencia entre dos líneas del color de acento.
  Widget _glow() {
    final text = _clip(content.verseText ?? '', 400);
    Widget line() => Container(width: 24, height: 1.4, color: style.accent);
    return Padding(
      padding: const EdgeInsets.fromLTRB(37, 48, 37, 43),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _brand(opacity: 0.9),
          Stack(
            alignment: Alignment.center,
            children: [
              // Brillo detrás del texto (se dibuja una sola vez al exportar).
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    style.accent.withValues(alpha: 0.2),
                    style.accent.withValues(alpha: 0),
                  ]),
                ),
              ),
              Column(
                children: [
                  Text(text,
                      textAlign: TextAlign.center,
                      style: _reading.copyWith(
                          fontSize: text.length > 220 ? 18 : 22.5, height: 1.45)),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      line(),
                      const SizedBox(width: 9),
                      Text(content.reference.toUpperCase(),
                          style: _label.copyWith(fontSize: 13.5, letterSpacing: 1.4)),
                      const SizedBox(width: 9),
                      line(),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Text('Reina-Valera 1909',
              style: TextStyle(
                  color: style.text.withValues(alpha: 0.55),
                  fontSize: 9.5,
                  letterSpacing: 0.7)),
        ],
      ),
    );
  }

  /// B · Página: el versículo en una hoja, con comillas grandes, versión,
  /// una línea fina y el logo al pie.
  Widget _page() {
    final text = _clip(content.verseText ?? '', 360);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: style.surface,
            borderRadius: BorderRadius.circular(19),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(29, 37, 29, 27),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 37,
                  child: Text('“',
                      style: _reading.copyWith(
                          fontSize: 80, height: 0.6, color: style.accent)),
                ),
                const SizedBox(height: 19),
                Text(text,
                    style: _reading.copyWith(
                        fontSize: text.length > 200 ? 16.5 : 20,
                        height: 1.5,
                        fontStyle: FontStyle.italic)),
                const SizedBox(height: 19),
                Text(content.reference,
                    style: TextStyle(
                        color: style.accent,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('Reina-Valera 1909',
                    style: TextStyle(
                        color: style.text.withValues(alpha: 0.6), fontSize: 9.5)),
                const SizedBox(height: 19),
                Container(height: 0.7, color: style.text.withValues(alpha: 0.14)),
                const SizedBox(height: 19),
                _brand(opacity: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// E · Nota: referencia, versículo citado y la reflexión con su formato.
  Widget _note(BuildContext context) {
    final verse = content.verseText;
    final note =
        _clipMarkdown(content.noteMarkdown ?? '', verse == null ? 700 : 480);
    final base = Theme.of(context);
    // El visor de notas toma los colores y la letra del tema de la tarjeta.
    final cardTheme = base.copyWith(
      textTheme: base.textTheme.apply(
          bodyColor: style.text, displayColor: style.text, fontFamily: readingFont),
      colorScheme: base.colorScheme.copyWith(
        primary: style.accent,
        onSurfaceVariant: style.text.withValues(alpha: 0.7),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 52, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _brand(opacity: 0.6),
          const Spacer(),
          if (content.reference.isNotEmpty)
            Text(content.reference.toUpperCase(), style: _label),
          if (content.subtitle != null && content.subtitle!.isNotEmpty) ...[
            if (content.reference.isNotEmpty) const SizedBox(height: 4),
            Text(content.subtitle!.toUpperCase(), style: _label),
          ],
          if (content.reference.isNotEmpty ||
              (content.subtitle?.isNotEmpty ?? false))
            const SizedBox(height: 14),
          if (verse != null) ...[
            Text(_clip(verse, 220),
                style: _reading.copyWith(
                    fontSize: 15,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                    color: style.text.withValues(alpha: 0.7))),
            const SizedBox(height: 20),
          ],
          Theme(
            data: cardTheme,
            child: DefaultTextStyle.merge(
              style: _reading.copyWith(fontSize: 17, height: 1.6),
              child: MediaQuery(
                // Tamaño fijo: la tarjeta se ve igual en todos los teléfonos.
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(0.95)),
                child: MarkdownView(note),
              ),
            ),
          ),
          const Spacer(),
          if (content.date != null)
            Text(content.date!,
                style: TextStyle(
                    color: style.text.withValues(alpha: 0.45), fontSize: 11)),
        ],
      ),
    );
  }
}
