// Formato en línea del editor como MODELO por caracteres.
//
// Antes, la barra insertaba o quitaba asteriscos y "==" alrededor de la
// selección mirando el texto crudo. Con las marcas ocultas eso fallaba: si
// la selección tocaba una marca invisible, o se combinaban negrita y
// resaltado, quedaban marcas dobles a la vista ("****", "=={yellow}=={…")
// y el formato no se podía quitar.
//
// Ahora cada cambio de formato:
//   1. Lee la línea y obtiene sus letras visibles, cada una con su estilo.
//   2. Cambia el estilo de las letras elegidas.
//   3. Vuelve a escribir la línea con marcas limpias y siempre en el mismo
//      orden: resaltado > subrayado > negrita/cursiva.
// Así cualquier combinación se puede poner y quitar sin dejar basura.
//
// Dart puro (sin Flutter): se puede probar aparte.

/// Formato en línea (no cruza saltos de línea). Mismo orden que el lector.
final inlineFormatPattern = RegExp(
  r'(==(?:\{(\w+)\})?)([^\n]+?)=='
  r'|(__)([^\n]+?)__'
  r'|(\*\*\*)([^\n]+?)\*\*\*'
  r'|(\*\*)((?:[^*\n]|\*[^*\n]+\*)+?)\*\*'
  r'|(\*)((?:[^*\n]|\*\*[^*\n]+\*\*)+?)\*(?!\*)',
);

/// Separador invisible entre dos formatos pegados ("**a**" + "*b*"), para
/// que sus marcas no se confundan. No se ve ni ocupa espacio.
const formatSeparator = '​';

/// Marcas sin contenido ("****") y separadores: se ocultan y se descartan.
final hiddenPairPattern =
    RegExp(r'\*\*\*\*\*\*|\*\*\*\*|==(?:\{\w+\})?==|____|​');

/// Prefijo de cita al inicio de una línea ("> ").
final quotePrefixPattern = RegExp(r'^\s*>\s?');

/// Prefijo de lista o cita ("- ", "* ", "1. ", "> ").
final listPrefixPattern = RegExp(r'^(\s*)(- |\* |\d+\. |> )');

final _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool isWordChar(String ch) => _wordChar.hasMatch(ch);
bool isBlankChar(String ch) => ch == ' ' || ch == '\t';

/// Atributos de formato en línea.
enum InlineAttr { bold, italic, underline, highlight }

/// Estilo de una letra visible.
class InlineStyle {
  const InlineStyle({
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.highlight,
  });

  static const plain = InlineStyle();

  final bool bold;
  final bool italic;
  final bool underline;

  /// Color del resaltado ('yellow', 'green'...) o null.
  final String? highlight;

  /// Combina con un formato interior (el resaltado interior manda).
  InlineStyle merge(InlineStyle inner) => InlineStyle(
        bold: bold || inner.bold,
        italic: italic || inner.italic,
        underline: underline || inner.underline,
        highlight: inner.highlight ?? highlight,
      );

  /// ¿Tiene el atributo? (para el resaltado: cualquier color).
  bool has(InlineAttr attr) => switch (attr) {
        InlineAttr.bold => bold,
        InlineAttr.italic => italic,
        InlineAttr.underline => underline,
        InlineAttr.highlight => highlight != null,
      };

  /// Copia con el atributo cambiado. [color] solo aplica al resaltado
  /// (null = sin resaltado); en los demás, [on] lo activa o lo quita.
  InlineStyle withAttr(InlineAttr attr, {bool on = false, String? color}) =>
      InlineStyle(
        bold: attr == InlineAttr.bold ? on : bold,
        italic: attr == InlineAttr.italic ? on : italic,
        underline: attr == InlineAttr.underline ? on : underline,
        highlight: attr == InlineAttr.highlight ? color : highlight,
      );

  @override
  bool operator ==(Object other) =>
      other is InlineStyle &&
      other.bold == bold &&
      other.italic == italic &&
      other.underline == underline &&
      other.highlight == highlight;

  @override
  int get hashCode => Object.hash(bold, italic, underline, highlight);
}

/// Letra visible: el carácter, su posición en la línea cruda y su estilo.
class StyledChar {
  const StyledChar(this.char, this.raw, this.style);

  final String char;
  final int raw;
  final InlineStyle style;
}

/// Una línea ya analizada.
class ParsedLine {
  ParsedLine(this.prefix, this.chars, this.spans);

  /// Prefijo de lista o cita, tal cual ("- ", "> "...). Puede estar vacío.
  final String prefix;

  /// Letras visibles (sin marcas) en orden.
  final List<StyledChar> chars;

  /// Zonas de formato: (inicio del contenido, fin del contenido, estilo).
  final List<(int, int, InlineStyle)> spans;

  /// Estilo que recibe una letra escrita en la posición cruda [raw]
  /// (el formato más interno que la contiene).
  InlineStyle styleAt(int raw) {
    var bestStart = -1;
    var best = InlineStyle.plain;
    for (final (start, end, style) in spans) {
      if (start <= raw && raw <= end && start > bestStart) {
        bestStart = start;
        best = style;
      }
    }
    return best;
  }

  /// Número de letras visibles antes de la posición cruda [raw].
  int visibleBefore(int raw) {
    var n = 0;
    for (final c in chars) {
      if (c.raw < raw) n++;
    }
    return n;
  }

  /// Posición cruda justo ANTES de la letra visible [index]
  /// (después de las marcas de apertura).
  int rawStartOf(int index) {
    if (index < chars.length) return chars[index].raw;
    return chars.isEmpty ? prefix.length : chars.last.raw + 1;
  }

  /// Posición cruda justo DESPUÉS de la letra visible [index] - 1
  /// (antes de las marcas de cierre).
  int rawEndOf(int index) =>
      index > 0 ? chars[index - 1].raw + 1 : rawStartOf(0);
}

/// Formato de una coincidencia: (apertura, contenido, cierre, estilo).
(String, String, String, InlineStyle) inlineMatchParts(RegExpMatch m) {
  if (m.group(1) != null) {
    return (m.group(1)!, m.group(3)!, '==',
        InlineStyle(highlight: m.group(2) ?? 'yellow'));
  }
  if (m.group(4) != null) {
    return (m.group(4)!, m.group(5)!, m.group(4)!,
        const InlineStyle(underline: true));
  }
  if (m.group(6) != null) {
    return (m.group(6)!, m.group(7)!, m.group(6)!,
        const InlineStyle(bold: true, italic: true));
  }
  if (m.group(8) != null) {
    return (m.group(8)!, m.group(9)!, m.group(8)!,
        const InlineStyle(bold: true));
  }
  return (m.group(10)!, m.group(11)!, m.group(10)!,
      const InlineStyle(italic: true));
}

/// Analiza una línea con las mismas reglas con que el editor la dibuja.
ParsedLine parseInlineLine(String line) {
  final quote = quotePrefixPattern.firstMatch(line);
  final list = quote == null ? listPrefixPattern.firstMatch(line) : null;
  final prefixLength = quote?.end ?? list?.end ?? 0;
  final chars = <StyledChar>[];
  final spans = <(int, int, InlineStyle)>[];

  void plain(String source, int base, InlineStyle style) {
    var last = 0;
    for (final e in hiddenPairPattern.allMatches(source)) {
      for (var k = last; k < e.start; k++) {
        chars.add(StyledChar(source[k], base + k, style));
      }
      last = e.end;
    }
    for (var k = last; k < source.length; k++) {
      chars.add(StyledChar(source[k], base + k, style));
    }
  }

  void walk(String source, int base, InlineStyle style) {
    var last = 0;
    for (final m in inlineFormatPattern.allMatches(source)) {
      plain(source.substring(last, m.start), base + last, style);
      final (open, inner, _, format) = inlineMatchParts(m);
      final innerStart = base + m.start + open.length;
      final combined = style.merge(format);
      spans.add((innerStart, innerStart + inner.length, combined));
      walk(inner, innerStart, combined);
      last = m.end;
    }
    plain(source.substring(last), base + last, style);
  }

  walk(line.substring(prefixLength), prefixLength, InlineStyle.plain);
  return ParsedLine(line.substring(0, prefixLength), chars, spans);
}

/// Escribe una línea con marcas limpias a partir de sus letras y estilos.
///
/// - Los espacios del borde de un formato quedan fuera ("**hola** ", no
///   "**hola **").
/// - Orden fijo de anidado: resaltado > subrayado > negrita/cursiva.
/// - Entre dos formatos pegados va un separador invisible.
String serializeInlineLine(
    String prefix, List<(String, InlineStyle)> source) {
  final chars = [for (final c in source) c.$1];
  final styles = [for (final c in source) c.$2];
  _trimEdges(chars, styles);

  final tokens = <(int, String)>[]; // (0 texto, 1 apertura, 2 cierre)

  void emphasis(int from, int to) {
    var k = from;
    while (k < to) {
      final s = styles[k];
      var j = k;
      while (j < to && styles[j].bold == s.bold && styles[j].italic == s.italic) {
        j++;
      }
      final marker = s.bold && s.italic
          ? '***'
          : s.bold
              ? '**'
              : s.italic
                  ? '*'
                  : '';
      if (marker.isNotEmpty) tokens.add((1, marker));
      tokens.add((0, chars.sublist(k, j).join()));
      if (marker.isNotEmpty) tokens.add((2, marker));
      k = j;
    }
  }

  void underline(int from, int to) {
    var k = from;
    while (k < to) {
      final on = styles[k].underline;
      var j = k;
      while (j < to && styles[j].underline == on) {
        j++;
      }
      if (on) tokens.add((1, '__'));
      emphasis(k, j);
      if (on) tokens.add((2, '__'));
      k = j;
    }
  }

  var k = 0;
  while (k < chars.length) {
    final color = styles[k].highlight;
    var j = k;
    while (j < chars.length && styles[j].highlight == color) {
      j++;
    }
    if (color != null) tokens.add((1, '=={$color}'));
    underline(k, j);
    if (color != null) tokens.add((2, '=='));
    k = j;
  }

  final out = StringBuffer(prefix);
  var previous = -1;
  for (final (kind, text) in tokens) {
    if (previous == 2 && kind == 1) out.write(formatSeparator);
    out.write(text);
    previous = kind;
  }
  return out.toString();
}

/// Quita cada atributo de los espacios que quedan en el borde de su zona.
void _trimEdges(List<String> chars, List<InlineStyle> styles) {
  final n = chars.length;
  for (final attr in InlineAttr.values) {
    Object? valueAt(int i) => attr == InlineAttr.highlight
        ? styles[i].highlight
        : (styles[i].has(attr) ? true : null);
    void clear(int i) => styles[i] = styles[i].withAttr(attr);

    var k = 0;
    while (k < n) {
      final v = valueAt(k);
      if (v == null) {
        k++;
        continue;
      }
      var j = k;
      while (j < n && valueAt(j) == v) {
        j++;
      }
      var s = k;
      var e = j;
      while (s < e && isBlankChar(chars[s])) {
        clear(s);
        s++;
      }
      while (e > s && isBlankChar(chars[e - 1])) {
        clear(e - 1);
        e--;
      }
      k = j;
    }
  }
}
