// Convierte un libro en Markdown (.md) en capítulos.
//
// Reglas para encontrar los capítulos:
//   - Si hay 2 o más títulos "# ", cada uno empieza un capítulo.
//   - Si no, se usan los "## " (y un único "# " se toma como nombre del libro).
//   - Si no, los "### ".
//   - Sin títulos: el texto se divide en partes de tamaño parecido.
// El texto antes del primer capítulo queda como "Introducción".
//
// También se adapta el Markdown "estándar" al de Holy: imágenes fuera,
// enlaces como texto, __negrita__ y _cursiva_ a **negrita** y *cursiva*.
//
// Dart puro (sin Flutter): se ejecuta en otro hilo con compute().

/// Capítulo ya separado.
class ImportedChapter {
  const ImportedChapter(this.title, this.content);
  final String title;
  final String content;
}

/// Libro ya separado en capítulos.
class ImportedBook {
  const ImportedBook({
    required this.title,
    required this.author,
    required this.chapters,
  });

  final String title;
  final String author;
  final List<ImportedChapter> chapters;
}

final _heading = RegExp(r'^(#{1,6})\s+(.+?)\s*#*\s*$');
final _image = RegExp(r'!\[[^\]]*\]\([^)]*\)');
final _link = RegExp(r'\[([^\]]+)\]\([^)]*\)');
final _html = RegExp(r'</?[a-zA-Z][^>\n]*>');
final _boldUnderscore = RegExp(r'__([^_\n]+?)__');
final _italicUnderscore = RegExp(r'(?<![\w*])_([^_\n]+?)_(?![\w])');
final _rule = RegExp(r'^\s*([-*_])(\s*\1){2,}\s*$');
final _fence = RegExp(r'^\s*(```|~~~)');
final _escape = RegExp(r'\\([\\`*_{}\[\]()#+\-.!>])');

/// Tamaño aproximado de cada parte cuando el libro no tiene títulos.
const _partSize = 12000;

/// Entrada para compute(): (texto, nombre del archivo).
ImportedBook parseMarkdownBookJob((String, String) job) =>
    parseMarkdownBook(job.$1, job.$2);

ImportedBook parseMarkdownBook(String source, String fileName) {
  var text = source.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  if (text.startsWith('﻿')) text = text.substring(1);

  // Encabezado YAML opcional (--- title: ... author: ... ---).
  String? metaTitle;
  var author = '';
  if (text.startsWith('---\n')) {
    final end = text.indexOf('\n---', 4);
    if (end > 0) {
      for (final line in text.substring(4, end).split('\n')) {
        final i = line.indexOf(':');
        if (i <= 0) continue;
        final key = line.substring(0, i).trim().toLowerCase();
        final value = line.substring(i + 1).trim().replaceAll(RegExp('^["\']|["\']\$'), '');
        if (key == 'title' || key == 'titulo' || key == 'título') metaTitle = value;
        if (key == 'author' || key == 'autor') author = value;
      }
      final after = text.indexOf('\n', end + 4);
      text = after < 0 ? '' : text.substring(after + 1);
    }
  }

  // Adaptar el Markdown y quitar lo que Holy no muestra.
  final lines = <String>[];
  for (var line in text.split('\n')) {
    if (_fence.hasMatch(line)) continue;
    if (_rule.hasMatch(line)) {
      lines.add('');
      continue;
    }
    line = line
        .replaceAll(_image, '')
        .replaceAllMapped(_link, (m) => m.group(1)!)
        .replaceAll(_html, '')
        .replaceAllMapped(_boldUnderscore, (m) => '**${m.group(1)}**')
        .replaceAllMapped(_italicUnderscore, (m) => '*${m.group(1)}*')
        .replaceAllMapped(_escape, (m) => m.group(1)!);
    lines.add(line.trimRight());
  }

  // ¿Con qué nivel de título se separan los capítulos?
  final counts = List.filled(7, 0);
  String? firstH1;
  for (final line in lines) {
    final m = _heading.firstMatch(line);
    if (m == null) continue;
    final level = m.group(1)!.length;
    counts[level]++;
    if (level == 1) firstH1 ??= _clean(m.group(2)!);
  }
  var splitLevel = 0;
  for (final level in const [1, 2, 3]) {
    if (counts[level] >= 2) {
      splitLevel = level;
      break;
    }
  }

  final title = (metaTitle != null && metaTitle.isNotEmpty)
      ? metaTitle
      : (counts[1] == 1 && firstH1 != null)
          ? firstH1
          : _titleFromFile(fileName);

  final chapters = <ImportedChapter>[];
  if (splitLevel == 0) {
    chapters.addAll(_splitBySize(lines, skipTitle: counts[1] == 1 ? firstH1 : null));
  } else {
    String? currentTitle;
    final buffer = <String>[];
    void flush() {
      final content = buffer.join('\n').trim();
      final chapterTitle = currentTitle;
      if (chapterTitle != null) {
        chapters.add(ImportedChapter(chapterTitle, content));
      } else if (content.isNotEmpty) {
        chapters.add(ImportedChapter('Introducción', content));
      }
      buffer.clear();
    }

    for (final line in lines) {
      final m = _heading.firstMatch(line);
      if (m != null) {
        final level = m.group(1)!.length;
        final headingText = _clean(m.group(2)!);
        if (level == splitLevel) {
          flush();
          currentTitle = headingText;
          continue;
        }
        // El único "# " cuando se separa por "## " es el nombre del libro.
        if (level < splitLevel && headingText == firstH1 && counts[1] == 1) {
          continue;
        }
      }
      buffer.add(line);
    }
    flush();
    // Capítulos sin texto (por ejemplo, el título de una "Parte"): se
    // conservan solo si tienen algo; si no, se descartan.
    chapters.removeWhere((c) => c.content.trim().isEmpty);
  }

  if (chapters.isEmpty) {
    chapters.add(const ImportedChapter('Texto completo', ''));
  }
  return ImportedBook(title: title, author: author, chapters: chapters);
}

/// Sin títulos: partes de ~12 000 caracteres, cortando entre párrafos.
List<ImportedChapter> _splitBySize(List<String> lines, {String? skipTitle}) {
  final parts = <ImportedChapter>[];
  final buffer = StringBuffer();
  void flush() {
    final content = buffer.toString().trim();
    if (content.isNotEmpty) {
      parts.add(ImportedChapter('Parte ${parts.length + 1}', content));
    }
    buffer.clear();
  }

  for (final line in lines) {
    final m = _heading.firstMatch(line);
    if (m != null && skipTitle != null && _clean(m.group(2)!) == skipTitle) {
      continue;
    }
    buffer.writeln(line);
    if (line.trim().isEmpty && buffer.length >= _partSize) flush();
  }
  flush();
  if (parts.length == 1) {
    return [ImportedChapter('Texto completo', parts.first.content)];
  }
  return parts;
}

/// Título sin marcas de formato.
String _clean(String heading) =>
    heading.replaceAll(RegExp(r'[*_=`]'), '').trim();

/// "el_poder_de_la_oracion.md" -> "El poder de la oracion"
String _titleFromFile(String fileName) {
  var name = fileName;
  final dot = name.lastIndexOf('.');
  if (dot > 0) name = name.substring(0, dot);
  name = name.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
  if (name.isEmpty) return 'Libro sin título';
  return name[0].toUpperCase() + name.substring(1);
}
