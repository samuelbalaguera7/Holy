// Markdown ligero de la app.
//
// Solo se admite un subconjunto pequeño, justo lo que ofrece la barra
// de formato:
//   **negrita**      *cursiva*      ***negrita y cursiva***
//   - viñeta         1. numerada    > cita
//
// Se usa un parser propio (unas pocas líneas) en vez de un paquete externo:
// es más liviano, no depende de terceros y muestra exactamente lo que la
// barra de herramientas produce.
//
// Este archivo es Dart puro (sin Flutter), así se puede probar fácilmente.

enum MdBlockType { paragraph, bullet, numbered, quote }

/// Bloque de texto: un párrafo, una lista o una cita.
class MdBlock {
  MdBlock(this.type, {this.start = 1});

  final MdBlockType type;

  /// Líneas del bloque ya SIN el marcador ("- ", "1. ", "> ").
  final List<String> lines = [];

  /// Número inicial de una lista numerada.
  final int start;
}

final _bulletLine = RegExp(r'^\s*[-*] (.*)$');
final _numberedLine = RegExp(r'^\s*(\d+)\. (.*)$');
final _quoteLine = RegExp(r'^\s*>\s?(.*)$');

/// Divide el texto en bloques. Una línea en blanco separa bloques;
/// líneas seguidas del mismo tipo forman un solo bloque.
List<MdBlock> parseMarkdownBlocks(String source) {
  final blocks = <MdBlock>[];
  MdBlock? current;

  for (final line in source.split('\n')) {
    if (line.trim().isEmpty) {
      current = null;
      continue;
    }

    MdBlockType type;
    String content;
    var number = 1;

    final bullet = _bulletLine.firstMatch(line);
    final numbered = _numberedLine.firstMatch(line);
    final quote = _quoteLine.firstMatch(line);
    if (bullet != null) {
      type = MdBlockType.bullet;
      content = bullet.group(1)!;
    } else if (numbered != null) {
      type = MdBlockType.numbered;
      number = int.tryParse(numbered.group(1)!) ?? 1;
      content = numbered.group(2)!;
    } else if (quote != null) {
      type = MdBlockType.quote;
      content = quote.group(1)!;
    } else {
      type = MdBlockType.paragraph;
      content = line;
    }

    if (current == null || current.type != type) {
      current = MdBlock(type, start: number);
      blocks.add(current);
    }
    current.lines.add(content);
  }
  return blocks;
}

/// Tipos de fragmento dentro de una línea.
enum MdInlineStyle { plain, bold, italic, boldItalic, underline, highlight }

/// Fragmento de texto con su estilo. [children] permite combinar formatos:
/// "**hola *mundo***".
class MdInline {
  MdInline(this.style, {this.text, this.children = const [], this.color});

  final MdInlineStyle style;
  final String? text;
  final List<MdInline> children;

  /// Color del resaltado ('yellow', 'green'...), solo en [MdInlineStyle.highlight].
  final String? color;
}

// Resaltado: =={green}texto== (sin color = amarillo).
// Subrayado: __texto__ (se conserva por compatibilidad con notas antiguas).
final _inlinePattern = RegExp(
  r'==(?:\{(\w+)\})?(.+?)=='
  r'|__(.+?)__'
  r'|\*\*\*(.+?)\*\*\*'
  r'|\*\*((?:[^*]|\*[^*]+\*)+?)\*\*'
  r'|\*((?:[^*]|\*\*[^*]+\*\*)+?)\*(?!\*)',
);

/// Pares vacíos que pudo dejar el editor ("****"): no se muestran.
final _emptyMarks = RegExp(r'\*\*\*\*\*\*|\*\*\*\*|==(?:\{\w+\})?==|____');

List<MdInline> parseInline(String source) {
  final text = source.replaceAll(_emptyMarks, '');
  final result = <MdInline>[];
  var last = 0;
  for (final m in _inlinePattern.allMatches(text)) {
    if (m.start > last) {
      result.add(MdInline(MdInlineStyle.plain, text: text.substring(last, m.start)));
    }
    if (m.group(2) != null) {
      result.add(MdInline(MdInlineStyle.highlight,
          color: m.group(1) ?? 'yellow', children: parseInline(m.group(2)!)));
    } else if (m.group(3) != null) {
      result.add(MdInline(MdInlineStyle.underline, children: parseInline(m.group(3)!)));
    } else if (m.group(4) != null) {
      result.add(MdInline(MdInlineStyle.boldItalic, text: m.group(4)));
    } else if (m.group(5) != null) {
      result.add(MdInline(MdInlineStyle.bold, children: parseInline(m.group(5)!)));
    } else {
      result.add(MdInline(MdInlineStyle.italic, children: parseInline(m.group(6)!)));
    }
    last = m.end;
  }
  if (last < text.length) {
    result.add(MdInline(MdInlineStyle.plain, text: text.substring(last)));
  }
  return result;
}

/// Texto sin marcas, para la vista previa en las listas de notas.
String markdownToPlainText(String source) => source
    .split('\n')
    .map((l) => l.replaceFirst(RegExp(r'^\s*([-*] |\d+\. |>\s?)'), ''))
    .join(' ')
    .replaceAll(RegExp(r'==(\{\w+\})?'), '')
    .replaceAll('*', '')
    .replaceAll('__', '')
    .replaceAll('\u200B', '') // separador invisible entre formatos
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
