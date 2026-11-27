import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Brightness;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/bible_reference.dart';
import '../models/enums.dart';
import '../theme/highlight_palette.dart';
import '../utils/formatters.dart';
import '../utils/markdown_utils.dart';

/// Texto de un pasaje citado ("Juan 3:16" + su texto).
class PassageText {
  const PassageText(this.reference, this.text);
  final String reference;
  final String text;
}

/// Todo lo necesario para exportar una nota.
class NoteExport {
  const NoteExport({
    required this.title,
    this.author = '',
    required this.markdown,
    required this.references,
    required this.referenceLabels,
    required this.createdAt,
    this.sectionName,
    this.passages = const [],
  });

  final String title;

  /// Autor del mensaje (notas personales).
  final String author;
  final String markdown;
  final List<BibleReference> references;

  /// "Juan 3:16", ya con el nombre del libro.
  final List<String> referenceLabels;
  final DateTime createdAt;

  /// Nombre de la sección personalizada (null = sección de un libro).
  final String? sectionName;

  /// Texto bíblico de las referencias (solo lo usa el PDF).
  final List<PassageText> passages;

  /// Título visible: el escrito o, si no hay, las referencias.
  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    if (referenceLabels.isNotEmpty) return referenceLabels.join('; ');
    return 'Devocional';
  }
}

/// Nota recibida en un archivo .holy, ya validada.
class HolyNoteFile {
  const HolyNoteFile({
    required this.title,
    this.author = '',
    required this.markdown,
    required this.references,
    required this.createdAt,
    this.sectionName,
  });

  final String title;
  final String author;
  final String markdown;
  final List<BibleReference> references;
  final DateTime createdAt;
  final String? sectionName;
}

/// Exporta notas como PDF o como archivo .holy y lee los .holy recibidos.
abstract final class NoteExportService {
  static const holyExtension = 'holy';
  static const _holyMime = 'application/octet-stream';

  // ---------------------------------------------------------------------
  // ARCHIVO .holy
  // ---------------------------------------------------------------------

  /// El contenido se guarda tal cual (Markdown): al abrirlo en Holy se ven
  /// las mismas negritas, cursivas, resaltados, listas y citas.
  static String encodeHolyFile(NoteExport e) => jsonEncode({
        'holy': 1,
        'type': 'note',
        'title': e.title,
        'author': e.author,
        'section': e.sectionName,
        'content': e.markdown,
        'references': [
          for (final r in e.references)
            [r.bookId, r.chapter, r.verseStart, r.verseEnd],
        ],
        'createdAt': e.createdAt.toUtc().toIso8601String(),
      });

  /// null si el texto no es una nota de Holy válida.
  static HolyNoteFile? parseHolyFile(String source) {
    try {
      final json = jsonDecode(source.trim());
      if (json is! Map || json['holy'] is! int || json['type'] != 'note') {
        return null;
      }
      final content = json['content'];
      if (content is! String) return null;
      final refs = <BibleReference>[];
      for (final item in (json['references'] as List? ?? const [])) {
        if (item is! List || item.length < 4) continue;
        final book = item[0];
        if (book is! int || book < 1 || book > 66) continue;
        final chapter = item[1] is int ? item[1] as int : null;
        final start = chapter != null && item[2] is int ? item[2] as int : null;
        var end = start != null && item[3] is int ? item[3] as int : null;
        if (end != null && end < start!) end = null;
        refs.add(BibleReference(
            bookId: book, chapter: chapter, verseStart: start, verseEnd: end));
      }
      final section = json['section'];
      return HolyNoteFile(
        title: (json['title'] as String? ?? '').trim(),
        author: json['author'] is String ? (json['author'] as String).trim() : '',
        markdown: content,
        references: refs,
        createdAt:
            DateTime.tryParse('${json['createdAt']}')?.toLocal() ?? DateTime.now(),
        sectionName: section is String && section.trim().isNotEmpty
            ? section.trim()
            : null,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> shareHolyFile(NoteExport e) async {
    final name = '${_slug(e.displayTitle)}.$holyExtension';
    await SharePlus.instance.share(ShareParams(
      files: [
        XFile.fromData(utf8.encode(encodeHolyFile(e)),
            name: name, mimeType: _holyMime),
      ],
      fileNameOverrides: [name],
      text: '${e.displayTitle}\nÁbrelo con la app Holy.',
    ));
  }

  // ---------------------------------------------------------------------
  // PDF
  // ---------------------------------------------------------------------

  static Future<void> sharePdf(NoteExport e) async {
    final bytes = await buildPdf(e);
    final name = '${_slug(e.displayTitle)}.pdf';
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, name: name, mimeType: 'application/pdf')],
      fileNameOverrides: [name],
      text: e.displayTitle,
    ));
  }

  /// RENDIMIENTO: las fuentes se leen una vez y el PDF se arma en otro
  /// hilo (compute), así la pantalla no se congela con notas largas.
  static Future<Uint8List> buildPdf(NoteExport e) async {
    final fonts = await Future.wait([
      for (final f in const [
        'font_lora_400',
        'font_lora_700',
        'font_lora_italic_400',
        'font_lora_italic_700',
      ])
        rootBundle.load('assets/data/$f.ttf'),
    ]);
    final highlights = {
      for (final c in HighlightColor.values)
        c.name: HighlightPalette.background(c, Brightness.light).toARGB32(),
    };
    final job = _PdfJob(
      title: e.displayTitle,
      author: e.author,
      date: formatDate(e.createdAt),
      references: e.referenceLabels.join('  ·  '),
      sectionName: e.sectionName,
      markdown: e.markdown,
      passages: [for (final p in e.passages) [p.reference, p.text]],
      fonts: [for (final f in fonts) f.buffer.asUint8List()],
      highlights: highlights,
    );
    return compute(_renderPdf, job);
  }

  /// "Mi devoción del día" -> "mi_devocion_del_dia"
  static String _slug(String text) {
    const from = 'áàäâéèëêíìïîóòöôúùüûñç';
    const to = 'aaaaeeeeiiiioooouuuunc';
    final buffer = StringBuffer();
    for (final ch in text.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      final c = i >= 0 ? to[i] : ch;
      buffer.write(RegExp(r'[a-z0-9]').hasMatch(c) ? c : '_');
    }
    var slug = buffer
        .toString()
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    if (slug.length > 40) slug = slug.substring(0, 40);
    return slug.isEmpty ? 'devocional' : slug;
  }
}

// -------------------------------------------------------------------------
// Armado del PDF (se ejecuta en otro hilo: solo datos simples).
// -------------------------------------------------------------------------

class _PdfJob {
  const _PdfJob({
    required this.title,
    required this.author,
    required this.date,
    required this.references,
    required this.sectionName,
    required this.markdown,
    required this.passages,
    required this.fonts,
    required this.highlights,
  });

  final String title;
  final String author;
  final String date;
  final String references;
  final String? sectionName;
  final String markdown;
  final List<List<String>> passages;
  final List<Uint8List> fonts;
  final Map<String, int> highlights;
}

const _ink = PdfColor.fromInt(0xFF2B2622);
const _muted = PdfColor.fromInt(0xFF7A6F66);
const _accent = PdfColor.fromInt(0xFFB08D57);
const _rule = PdfColor.fromInt(0xFFE4DACB);
const _passageBg = PdfColor.fromInt(0xFFF8F3EA);

Future<Uint8List> _renderPdf(_PdfJob job) async {
  pw.Font font(int i) => pw.Font.ttf(ByteData.sublistView(job.fonts[i]));
  final theme = pw.ThemeData.withFont(
    base: font(0),
    bold: font(1),
    italic: font(2),
    boldItalic: font(3),
  );
  final body = pw.TextStyle(fontSize: 11.5, color: _ink, lineSpacing: 4);

  final doc = pw.Document(title: job.title, author: 'Holy', creator: 'Holy');
  doc.addPage(pw.MultiPage(
    theme: theme,
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(56, 52, 56, 48),
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    footer: (context) => pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 16),
      child: pw.Text(
        'Holy  ·  ${context.pageNumber} de ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 8.5, color: _muted),
      ),
    ),
    build: (context) => [
      pw.Text('HOLY',
          style: pw.TextStyle(
              fontSize: 9,
              letterSpacing: 3,
              color: _accent,
              fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 10),
      pw.Text(job.title,
          style: pw.TextStyle(
              fontSize: 22, color: _ink, fontWeight: pw.FontWeight.bold)),
      if (job.author.isNotEmpty) ...[
        pw.SizedBox(height: 3),
        pw.Text(job.author,
            style: pw.TextStyle(
                fontSize: 12, color: _accent, fontWeight: pw.FontWeight.bold)),
      ],
      pw.SizedBox(height: 6),
      pw.Text(
        [job.date, if (job.sectionName != null) job.sectionName!].join('  ·  '),
        style: const pw.TextStyle(fontSize: 9.5, color: _muted),
      ),
      if (job.references.isNotEmpty) ...[
        pw.SizedBox(height: 4),
        pw.Text(job.references,
            style: pw.TextStyle(
                fontSize: 10, color: _accent, fontStyle: pw.FontStyle.italic)),
      ],
      pw.SizedBox(height: 14),
      pw.Divider(color: _rule, thickness: 0.8),
      pw.SizedBox(height: 10),
      for (final p in job.passages) ..._passage(p[0], p[1]),
      if (job.passages.isNotEmpty) pw.SizedBox(height: 8),
      ..._blocks(job.markdown, body, job.highlights),
    ],
  ));
  return doc.save();
}

List<pw.Widget> _passage(String reference, String text) => [
      pw.Container(
        padding: const pw.EdgeInsets.fromLTRB(14, 10, 14, 10),
        margin: const pw.EdgeInsets.only(bottom: 8),
        decoration: const pw.BoxDecoration(
          color: _passageBg,
          border: pw.Border(left: pw.BorderSide(color: _accent, width: 2.5)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(reference,
                style: pw.TextStyle(
                    fontSize: 9.5,
                    color: _accent,
                    fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(text,
                style: pw.TextStyle(
                    fontSize: 10.5,
                    color: _ink,
                    lineSpacing: 3,
                    fontStyle: pw.FontStyle.italic)),
          ],
        ),
      ),
    ];

List<pw.Widget> _blocks(
    String markdown, pw.TextStyle body, Map<String, int> highlights) {
  pw.Widget rich(String line, pw.TextStyle style) => pw.RichText(
        text: pw.TextSpan(
          style: style,
          children: [
            for (final part in parseInline(line)) _span(part, style, highlights),
          ],
        ),
      );

  final widgets = <pw.Widget>[];
  for (final block in parseMarkdownBlocks(markdown)) {
    switch (block.type) {
      case MdBlockType.paragraph:
        // Cada línea por separado: un párrafo largo puede pasar de página.
        for (final line in block.lines) {
          widgets
            ..add(rich(line, body))
            ..add(pw.SizedBox(height: 4));
        }
      case MdBlockType.bullet:
      case MdBlockType.numbered:
        for (var i = 0; i < block.lines.length; i++) {
          final marker = block.type == MdBlockType.bullet
              ? '•'
              : '${block.start + i}.';
          widgets.add(pw.Padding(
            padding: const pw.EdgeInsets.only(left: 6, bottom: 3),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                    width: 18,
                    child: pw.Text(marker,
                        style: body.copyWith(color: _accent))),
                pw.Expanded(child: rich(block.lines[i], body)),
              ],
            ),
          ));
        }
      case MdBlockType.quote:
        for (final line in block.lines) {
          widgets.add(pw.Container(
            padding: const pw.EdgeInsets.fromLTRB(12, 2, 0, 2),
            decoration: const pw.BoxDecoration(
              border: pw.Border(left: pw.BorderSide(color: _accent, width: 2)),
            ),
            child: rich(line,
                body.copyWith(color: _muted, fontStyle: pw.FontStyle.italic)),
          ));
        }
    }
    widgets.add(pw.SizedBox(height: 8));
  }
  return widgets;
}

pw.InlineSpan _span(
    MdInline part, pw.TextStyle style, Map<String, int> highlights) {
  List<pw.InlineSpan> children(pw.TextStyle s) =>
      [for (final c in part.children) _span(c, s, highlights)];

  switch (part.style) {
    case MdInlineStyle.plain:
      return pw.TextSpan(text: _clean(part.text), style: style);
    case MdInlineStyle.bold:
      final s = style.copyWith(fontWeight: pw.FontWeight.bold);
      return pw.TextSpan(style: s, children: children(s));
    case MdInlineStyle.italic:
      final s = style.copyWith(fontStyle: pw.FontStyle.italic);
      return pw.TextSpan(style: s, children: children(s));
    case MdInlineStyle.boldItalic:
      return pw.TextSpan(
        text: _clean(part.text),
        style: style.copyWith(
            fontWeight: pw.FontWeight.bold, fontStyle: pw.FontStyle.italic),
      );
    case MdInlineStyle.underline:
      final s = style.copyWith(decoration: pw.TextDecoration.underline);
      return pw.TextSpan(style: s, children: children(s));
    case MdInlineStyle.highlight:
      final color = highlights[part.color] ?? highlights['yellow']!;
      final s = style.copyWith(
          background: pw.BoxDecoration(color: PdfColor.fromInt(color)));
      return pw.TextSpan(style: s, children: children(s));
  }
}

/// Sin el separador invisible entre formatos (la fuente no lo trae).
String? _clean(String? text) => text?.replaceAll('\u200B', '');
