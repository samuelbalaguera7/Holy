import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/enums.dart';
import '../../theme/highlight_palette.dart';
import 'inline_format.dart';

/// Formatos que se aplican a líneas completas.
enum LineFormat { bullet, numbered, quote }

/// TextEditingController que sabe aplicar formato Markdown al texto.
///
/// Es un TextField normal de Flutter (liviano y rápido); el "formato" son
/// simplemente marcas de texto (**, *, - , 1. , > ) que se insertan o se
/// quitan. Además continúa las listas al presionar Enter, como en
/// cualquier procesador de texto.
class MarkdownEditingController extends TextEditingController {
  MarkdownEditingController({super.text});

  static final _listLine = RegExp(r'^(\s*)(- |\* |(\d+)\. |> )(.*)$');
  static final _anyPrefix = RegExp(r'^(\s*)(- |\* |\d+\. |> )');

  // ---------------------------------------------------------------------
  // Continuación automática de listas
  // ---------------------------------------------------------------------

  /// Todo cambio de texto pasa por aquí (teclado, pegar, código).
  @override
  set value(TextEditingValue newValue) {
    final old = value;
    var next = _continueList(old, newValue) ?? newValue;
    next = _smartBackspace(old, next) ?? next;
    next = _applyPending(old, next);
    super.value = _snapSelection(old, next);
  }

  /// Si el usuario acaba de presionar Enter en una línea de lista:
  ///   - con contenido  -> la nueva línea empieza con "- " o "N+1. "
  ///   - vacía          -> se termina la lista (se quita el marcador)
  /// Devuelve null si no aplica.
  TextEditingValue? _continueList(
      TextEditingValue old, TextEditingValue next) {
    final sel = next.selection;
    if (!sel.isValid || !sel.isCollapsed) return null;
    if (next.text.length != old.text.length + 1) return null;

    final pos = sel.baseOffset; // justo después del carácter insertado
    if (pos < 1 || next.text[pos - 1] != '\n') return null;
    // Confirmar que lo ÚNICO que cambió fue ese salto de línea.
    if (next.text.substring(0, pos - 1) + next.text.substring(pos) !=
        old.text) {
      return null;
    }

    final lineStart = pos >= 2 ? next.text.lastIndexOf('\n', pos - 2) + 1 : 0;
    final line = next.text.substring(lineStart, pos - 1);
    final match = _listLine.firstMatch(line);
    if (match == null) return null;

    final indent = match.group(1)!;
    final marker = match.group(2)!;
    final number = match.group(3);
    final content = match.group(4)!;

    if (content.trim().isEmpty) {
      // Enter en un elemento vacío: termina la lista.
      final text =
          next.text.substring(0, lineStart) + next.text.substring(pos);
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: lineStart),
      );
    }

    final nextMarker =
        number != null ? '${(int.tryParse(number) ?? 0) + 1}. ' : marker;
    final insert = '$indent$nextMarker';
    return TextEditingValue(
      text: next.text.substring(0, pos) + insert + next.text.substring(pos),
      selection: TextSelection.collapsed(offset: pos + insert.length),
    );
  }

  // ---------------------------------------------------------------------
  // Formato en línea: negrita, cursiva, subrayado y resaltado
  // ---------------------------------------------------------------------
  //
  // Se trabaja sobre las LETRAS VISIBLES (ver inline_format.dart): se cambia
  // su estilo y la línea se vuelve a escribir con marcas limpias. Por eso
  // no importa si la selección toca marcas ocultas ni cuántos formatos se
  // combinen: todo se puede poner y quitar.

  /// Estilo para lo próximo que se escriba. Se usa al tocar un formato con
  /// el cursor fuera de una palabra (por ejemplo, para empezar a escribir en
  /// negrita, o para dejar de escribir en negrita al final de una palabra).
  InlineStyle? _pendingStyle;
  int _pendingOffset = -1;

  void toggleBold() => _toggleInline(InlineAttr.bold);
  void toggleItalic() => _toggleInline(InlineAttr.italic);
  void toggleUnderline() => _toggleInline(InlineAttr.underline);

  /// Resalta la selección (o la palabra del cursor) con [color]. Si ya
  /// tiene ese color se quita; otro color lo cambia. null = quitar.
  void toggleHighlight(HighlightColor? color) =>
      _toggleInline(InlineAttr.highlight, color: color?.name);

  /// Estilo en el cursor o común a toda la selección (para la barra).
  InlineStyle get activeStyle {
    final sel = selection;
    final t = text;
    if (!sel.isValid || sel.end > t.length) return InlineStyle.plain;
    final lines = _lineRanges(t);
    if (sel.isCollapsed) {
      final pending = _pendingStyle;
      if (pending != null && _pendingOffset == sel.baseOffset) return pending;
      final (ls, le) = lines[_lineIndexAt(lines, sel.baseOffset)];
      final p = parseInlineLine(t.substring(ls, le));
      final c = sel.baseOffset - ls;
      return c >= p.prefix.length ? p.styleAt(c) : InlineStyle.plain;
    }
    final styles = <InlineStyle>[];
    for (final (ls, le) in lines) {
      if (le < sel.start || ls > sel.end) continue;
      for (final ch in parseInlineLine(t.substring(ls, le)).chars) {
        final pos = ls + ch.raw;
        if (pos >= sel.start && pos < sel.end && !isBlankChar(ch.char)) {
          styles.add(ch.style);
        }
      }
    }
    if (styles.isEmpty) return InlineStyle.plain;
    final color = styles.first.highlight;
    return InlineStyle(
      bold: styles.every((s) => s.bold),
      italic: styles.every((s) => s.italic),
      underline: styles.every((s) => s.underline),
      highlight: styles.every((s) => s.highlight == color) ? color : null,
    );
  }

  /// Inicio y fin de cada línea del texto.
  static List<(int, int)> _lineRanges(String t) {
    final result = <(int, int)>[];
    var start = 0;
    for (final line in t.split('\n')) {
      result.add((start, start + line.length));
      start += line.length + 1;
    }
    return result;
  }

  static int _lineIndexAt(List<(int, int)> lines, int offset) {
    for (var i = 0; i < lines.length; i++) {
      if (offset >= lines[i].$1 && offset <= lines[i].$2) return i;
    }
    return lines.length - 1;
  }

  void _toggleInline(InlineAttr attr, {String? color}) {
    final t = text;
    final sel = selection.isValid && selection.end <= t.length
        ? selection
        : TextSelection.collapsed(offset: t.length);
    final lines = _lineRanges(t);

    if (sel.isCollapsed) {
      final offset = sel.baseOffset;
      final li = _lineIndexAt(lines, offset);
      final (ls, le) = lines[li];
      final p = parseInlineLine(t.substring(ls, le));
      final c = offset - ls;
      final vc = p.visibleBefore(c);
      final n = p.chars.length;
      // Cursor dentro de una palabra: se aplica a la palabra completa.
      if (vc > 0 &&
          vc < n &&
          isWordChar(p.chars[vc - 1].char) &&
          isWordChar(p.chars[vc].char)) {
        var vs = vc;
        var ve = vc;
        while (vs > 0 && isWordChar(p.chars[vs - 1].char)) {
          vs--;
        }
        while (ve < n && isWordChar(p.chars[ve].char)) {
          ve++;
        }
        _applyInline([(li, vs, ve)], attr, color, cursor: c);
        return;
      }
      // Fuera de una palabra: cambia el estilo de lo que se escriba ahora.
      final pending = _pendingStyle;
      final current = pending != null && _pendingOffset == offset
          ? pending
          : (c >= p.prefix.length ? p.styleAt(c) : InlineStyle.plain);
      _pendingStyle = attr == InlineAttr.highlight
          ? current.withAttr(attr,
              color: color == null || current.highlight == color ? null : color)
          : current.withAttr(attr, on: !current.has(attr));
      _pendingOffset = offset;
      notifyListeners(); // la barra muestra el estado nuevo
      return;
    }

    // Selección: letras visibles elegidas en cada línea.
    final targets = <(int, int, int)>[];
    final parsed = <int, ParsedLine>{};
    for (var li = 0; li < lines.length; li++) {
      final (ls, le) = lines[li];
      if (le < sel.start || ls > sel.end || ls == sel.end) continue;
      final p = parseInlineLine(t.substring(ls, le));
      parsed[li] = p;
      targets.add((
        li,
        p.visibleBefore(math.max(sel.start - ls, 0)),
        p.visibleBefore(math.min(sel.end, le) - ls),
      ));
    }
    // Sin espacios en los bordes: "**palabra** " y no "**palabra **".
    while (targets.isNotEmpty) {
      var (li, vs, ve) = targets.first;
      final chars = parsed[li]!.chars;
      while (vs < ve && isBlankChar(chars[vs].char)) {
        vs++;
      }
      if (vs >= ve) {
        targets.removeAt(0);
        continue;
      }
      targets[0] = (li, vs, ve);
      break;
    }
    while (targets.isNotEmpty) {
      var (li, vs, ve) = targets.last;
      final chars = parsed[li]!.chars;
      while (ve > vs && isBlankChar(chars[ve - 1].char)) {
        ve--;
      }
      if (vs >= ve) {
        targets.removeLast();
        continue;
      }
      targets[targets.length - 1] = (li, vs, ve);
      break;
    }
    targets.removeWhere((target) => target.$2 >= target.$3);
    if (targets.isEmpty) return;
    _applyInline(targets, attr, color);
  }

  /// Aplica o quita [attr] en las letras visibles [vs, ve) de cada línea.
  /// Si TODAS ya lo tienen, se quita; si no, se aplica a todas.
  void _applyInline(
    List<(int, int, int)> targets,
    InlineAttr attr,
    String? color, {
    int? cursor,
  }) {
    final lines = text.split('\n');
    final parsed = {
      for (final (li, _, _) in targets) li: parseInlineLine(lines[li]),
    };
    final selected = [
      for (final (li, vs, ve) in targets) ...parsed[li]!.chars.sublist(vs, ve),
    ];

    final InlineStyle Function(InlineStyle) change;
    if (attr == InlineAttr.highlight) {
      final same =
          color != null && selected.every((c) => c.style.highlight == color);
      final newColor = color == null || same ? null : color;
      change = (s) => s.withAttr(attr, color: newColor);
    } else {
      final on = !selected.every((c) => c.style.has(attr));
      change = (s) => s.withAttr(attr, on: on);
    }

    for (final (li, vs, ve) in targets) {
      final p = parsed[li]!;
      lines[li] = serializeInlineLine(p.prefix, [
        for (var k = 0; k < p.chars.length; k++)
          (
            p.chars[k].char,
            k >= vs && k < ve ? change(p.chars[k].style) : p.chars[k].style,
          ),
      ]);
    }

    final newText = lines.join('\n');
    final ranges = _lineRanges(newText);
    final (firstLine, firstStart, _) = targets.first;
    final (lastLine, _, lastEnd) = targets.last;
    final first = parseInlineLine(lines[firstLine]);
    final TextSelection newSelection;
    if (cursor != null) {
      // El cursor se queda en la misma letra de la palabra.
      final before = parsed[firstLine]!.visibleBefore(cursor);
      final pos = before > firstStart
          ? first.rawEndOf(before)
          : first.rawStartOf(before);
      newSelection =
          TextSelection.collapsed(offset: ranges[firstLine].$1 + pos);
    } else {
      // La misma selección visible, ya con las marcas nuevas.
      final last =
          lastLine == firstLine ? first : parseInlineLine(lines[lastLine]);
      newSelection = TextSelection(
        baseOffset: ranges[firstLine].$1 + first.rawStartOf(firstStart),
        extentOffset: ranges[lastLine].$1 + last.rawEndOf(lastEnd),
      );
    }
    value = TextEditingValue(text: newText, selection: newSelection);
  }

  /// Si hay un estilo pendiente y se acaba de escribir en el cursor, esas
  /// letras reciben el estilo. Cualquier otro cambio lo anula.
  TextEditingValue _applyPending(TextEditingValue old, TextEditingValue next) {
    final pending = _pendingStyle;
    if (pending == null) return next;
    final c = _pendingOffset;
    final k = next.text.length - old.text.length;
    final sel = next.selection;
    final typing = old.selection.isValid &&
        old.selection.isCollapsed &&
        old.selection.baseOffset == c &&
        c <= old.text.length &&
        k > 0 &&
        sel.isValid &&
        sel.isCollapsed &&
        sel.baseOffset == c + k &&
        next.text.startsWith(old.text.substring(0, c)) &&
        next.text.substring(c + k) == old.text.substring(c);
    if (!typing) {
      if (next.text != old.text ||
          !sel.isCollapsed ||
          sel.baseOffset != c) {
        _pendingStyle = null;
      }
      return next;
    }
    final inserted = next.text.substring(c, c + k);
    if (inserted.contains('\n')) {
      _pendingStyle = null;
      return next;
    }
    if (inserted.trim().isEmpty) {
      // Un espacio no lleva formato: el estilo espera a la siguiente letra.
      _pendingOffset = c + k;
      return next;
    }
    final t = next.text;
    final ls = c == 0 ? 0 : t.lastIndexOf('\n', c - 1) + 1;
    var le = t.indexOf('\n', c);
    if (le < 0) le = t.length;
    final p = parseInlineLine(t.substring(ls, le));
    final lo = c - ls;
    final line = serializeInlineLine(p.prefix, [
      for (final ch in p.chars)
        (ch.char, ch.raw >= lo && ch.raw < lo + k ? pending : ch.style),
    ]);
    final count = p.visibleBefore(lo + k);
    final cursor = ls + parseInlineLine(line).rawEndOf(count);
    _pendingStyle = null;
    return TextEditingValue(
      text: t.substring(0, ls) + line + t.substring(le),
      selection: TextSelection.collapsed(offset: cursor),
    );
  }

  // ---------------------------------------------------------------------
  // Formato directo: las marcas (**, =={yellow}, > …) son invisibles
  // ---------------------------------------------------------------------
  //
  // El texto se sigue guardando como Markdown (liviano y portable), pero en
  // el editor las marcas no se ven ni ocupan espacio: solo se ve el formato
  // ya aplicado. El cursor y la tecla de borrar las saltan solos.

  /// Formato en línea (no cruza saltos de línea). Ver inline_format.dart.
  static final _editorPattern = inlineFormatPattern;

  /// Pares vacíos ("****") y separadores invisibles: no se muestran.
  static final _emptyPair = hiddenPairPattern;

  /// Prefijo de cita al inicio de una línea ("> ").
  static final _quotePrefix = quotePrefixPattern;

  /// Marca invisible y sin ancho.
  static const _hidden = TextStyle(
    fontSize: 0.01,
    color: Color(0x00000000),
    letterSpacing: 0,
  );

  /// Partes de un formato: (apertura, contenido, cierre, estilo).
  static (String, String, String, TextStyle Function(Brightness)) _parts(
      RegExpMatch m) {
    if (m.group(1) != null) {
      return (m.group(1)!, m.group(3)!, '==', (b) => TextStyle(
            backgroundColor: HighlightPalette.background(
                HighlightColor.values.asNameMap()[m.group(2)] ??
                    HighlightColor.yellow,
                b),
            height: 1.25,
          ));
    }
    if (m.group(4) != null) {
      return (m.group(4)!, m.group(5)!, m.group(4)!,
          (_) => const TextStyle(decoration: TextDecoration.underline));
    }
    if (m.group(6) != null) {
      return (m.group(6)!, m.group(7)!, m.group(6)!,
          (_) => const TextStyle(
              fontWeight: FontWeight.bold, fontStyle: FontStyle.italic));
    }
    if (m.group(8) != null) {
      return (m.group(8)!, m.group(9)!, m.group(8)!,
          (_) => const TextStyle(fontWeight: FontWeight.bold));
    }
    return (m.group(10)!, m.group(11)!, m.group(10)!,
        (_) => const TextStyle(fontStyle: FontStyle.italic));
  }

  /// RENDIMIENTO: una expresión regular por línea en cada pulsación;
  /// imperceptible incluso en notas largas.
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final quoteStyle = TextStyle(
      fontStyle: FontStyle.italic,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final listMarker = TextStyle(color: theme.colorScheme.primary);
    final spans = <InlineSpan>[];
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final quote = _quotePrefix.firstMatch(line);
      final list = quote == null ? _anyPrefix.firstMatch(line) : null;
      if (quote != null) {
        spans
          ..add(TextSpan(text: quote.group(0), style: _hidden))
          ..add(TextSpan(
              style: quoteStyle,
              children: _styled(line.substring(quote.end), brightness)));
      } else if (list != null) {
        // "- " y "1. " se ven como viñeta y número, en el color de acento.
        spans
          ..add(TextSpan(text: list.group(0), style: listMarker))
          ..addAll(_styled(line.substring(list.end), brightness));
      } else {
        spans.addAll(_styled(line, brightness));
      }
      if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
    }
    return TextSpan(style: style, children: spans);
  }

  List<InlineSpan> _styled(String source, Brightness brightness) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _editorPattern.allMatches(source)) {
      if (m.start > last) spans.addAll(_plain(source.substring(last, m.start)));
      final (open, inner, close, format) = _parts(m);
      spans
        ..add(TextSpan(text: open, style: _hidden))
        ..add(TextSpan(
            style: format(brightness), children: _styled(inner, brightness)))
        ..add(TextSpan(text: close, style: _hidden));
      last = m.end;
    }
    if (last < source.length) spans.addAll(_plain(source.substring(last)));
    return spans;
  }

  /// Texto sin formato; los pares vacíos ("****") quedan ocultos.
  List<InlineSpan> _plain(String source) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _emptyPair.allMatches(source)) {
      if (m.start > last) spans.add(TextSpan(text: source.substring(last, m.start)));
      spans.add(TextSpan(text: m.group(0), style: _hidden));
      last = m.end;
    }
    if (last < source.length) spans.add(TextSpan(text: source.substring(last)));
    return spans;
  }

  // --- Posiciones de las marcas ocultas -----------------------------------

  /// Marcas ocultas como rangos [inicio, fin), y formatos como
  /// (inicio, inicioContenido, finContenido, fin).
  static ({
    List<(int, int, bool)> hidden,
    List<(int, int, int, int)> formats,
  }) _scan(String t) {
    final hidden = <(int, int, bool)>[]; // (inicio, fin, esCita)
    final formats = <(int, int, int, int)>[];

    void inline(String source, int base) {
      var last = 0;
      for (final m in _editorPattern.allMatches(source)) {
        for (final e in _emptyPair.allMatches(source.substring(last, m.start))) {
          hidden.add((base + last + e.start, base + last + e.end, false));
        }
        final (open, inner, close, _) = _parts(m);
        final innerStart = m.start + open.length;
        final innerEnd = m.end - close.length;
        hidden
          ..add((base + m.start, base + innerStart, false))
          ..add((base + innerEnd, base + m.end, false));
        formats.add((base + m.start, base + innerStart, base + innerEnd, base + m.end));
        inline(inner, base + innerStart);
        last = m.end;
      }
      for (final e in _emptyPair.allMatches(source.substring(last))) {
        hidden.add((base + last + e.start, base + last + e.end, false));
      }
    }

    var offset = 0;
    for (final line in t.split('\n')) {
      final quote = _quotePrefix.firstMatch(line);
      final list = quote == null ? _anyPrefix.firstMatch(line) : null;
      if (quote != null) {
        hidden.add((offset, offset + quote.end, true));
        inline(line.substring(quote.end), offset + quote.end);
      } else if (list != null) {
        inline(line.substring(list.end), offset + list.end);
      } else {
        inline(line, offset);
      }
      offset += line.length + 1;
    }
    return (hidden: hidden, formats: formats);
  }

  static (int, int, bool)? _rangeAt(List<(int, int, bool)> ranges, int pos) {
    for (final r in ranges) {
      if (pos >= r.$1 && pos < r.$2) return r;
    }
    return null;
  }

  /// Borrar hacia atrás junto a una marca oculta: se borra la letra visible
  /// (no la marca). Si el formato se queda vacío, se quita completo. Al
  /// inicio de una cita, borrar quita la cita.
  TextEditingValue? _smartBackspace(TextEditingValue old, TextEditingValue next) {
    final c = old.selection.baseOffset;
    if (!old.selection.isValid || !old.selection.isCollapsed) return null;
    if (!next.selection.isCollapsed || next.selection.baseOffset != c - 1) return null;
    final t = old.text;
    if (c < 1 || next.text.length != t.length - 1) return null;
    if (t.substring(0, c - 1) + t.substring(c) != next.text) return null;

    final scan = _scan(t);
    var p = c - 1;
    final hit = _rangeAt(scan.hidden, p);
    if (hit != null) {
      if (hit.$3) {
        // Inicio de una cita: se quita la cita de esa línea.
        return TextEditingValue(
          text: t.replaceRange(hit.$1, hit.$2, ''),
          selection: TextSelection.collapsed(offset: hit.$1),
        );
      }
      // Saltar todas las marcas seguidas hasta la letra visible anterior.
      var q = hit.$1;
      while (q > 0) {
        final r = _rangeAt(scan.hidden, q - 1);
        if (r == null || r.$3) break;
        q = r.$1;
      }
      if (q == 0) return old; // no hay nada visible antes
      p = q - 1;
    } else {
      // Letra visible: borrado normal, salvo que vacíe un formato.
      return _removeIfEmpty(scan.formats, t, p, c);
    }
    return _removeIfEmpty(scan.formats, t, p, c) ??
        TextEditingValue(
          text: t.replaceRange(p, p + 1, ''),
          selection: TextSelection.collapsed(offset: c - 1),
        );
  }

  /// Si [p] es la única letra de un formato, se borra el formato entero
  /// (así no quedan marcas sueltas como "****").
  TextEditingValue? _removeIfEmpty(
      List<(int, int, int, int)> formats, String t, int p, int cursor) {
    (int, int, int, int)? target;
    for (final f in formats) {
      if (f.$2 == p && f.$3 == p + 1) {
        if (target == null || f.$1 > target.$1) target = f; // el más interno
      }
    }
    if (target == null) return null;
    return TextEditingValue(
      text: t.replaceRange(target.$1, target.$4, ''),
      selection: TextSelection.collapsed(offset: target.$1),
    );
  }

  /// El cursor nunca queda "dentro" de una marca oculta: se mueve al borde
  /// en la dirección en que iba.
  TextEditingValue _snapSelection(TextEditingValue old, TextEditingValue next) {
    final sel = next.selection;
    if (!sel.isValid || !sel.isCollapsed || !next.composing.isCollapsed) {
      return next;
    }
    final off = sel.baseOffset;
    final ranges = _scan(next.text).hidden;
    final r = _rangeAt(ranges, off);
    if (r == null || (off == r.$1 && !r.$3)) return next;
    final movingLeft =
        old.selection.isValid && old.text == next.text && off < old.selection.baseOffset;
    int target;
    if (r.$3) {
      // Cita: el cursor va después del "> " (o a la línea anterior).
      target = movingLeft && r.$1 > 0 ? r.$1 - 1 : r.$2;
    } else {
      target = movingLeft ? r.$1 : r.$2;
    }
    if (target == off) return next;
    return next.copyWith(selection: TextSelection.collapsed(offset: target));
  }

  /// Inserta un bloque (por ejemplo una cita) en [at], separado del texto
  /// de alrededor por líneas en blanco, y deja el cursor después.
  void insertBlock(String block, {int? at}) {
    final t = text;
    var pos = at ?? selection.baseOffset;
    if (pos < 0 || pos > t.length) pos = t.length;
    final before = t.substring(0, pos);
    final after = t.substring(pos);
    final pre = before.isEmpty || before.endsWith('\n\n')
        ? ''
        : before.endsWith('\n')
            ? '\n'
            : '\n\n';
    final post = after.startsWith('\n') ? '\n' : '\n\n';
    final insert = '$pre$block$post';
    value = TextEditingValue(
      text: before + insert + after,
      selection: TextSelection.collapsed(offset: pos + insert.length),
    );
  }
  // ---------------------------------------------------------------------
  // Listas y citas
  // ---------------------------------------------------------------------

  /// Aplica o quita un formato de línea en todas las líneas seleccionadas.
  /// Si todas ya lo tienen, se quita; si no, se aplica (reemplazando
  /// cualquier otro formato de línea que tuvieran).
  void toggleLineFormat(LineFormat format) {
    final t = text;
    final sel = selection.isValid
        ? selection
        : TextSelection.collapsed(offset: t.length);

    final start = sel.start == 0 ? 0 : t.lastIndexOf('\n', sel.start - 1) + 1;
    var searchFrom = sel.end;
    if (!sel.isCollapsed && sel.end > start && t[sel.end - 1] == '\n') {
      searchFrom = sel.end - 1; // la selección terminó justo tras un Enter
    }
    var end = t.indexOf('\n', searchFrom);
    if (end == -1) end = t.length;

    final lines = t.substring(start, end).split('\n');
    final single = lines.length == 1;
    bool counts(String l) => single || l.trim().isNotEmpty;

    final relevant = lines.where(counts);
    final remove = relevant.isNotEmpty &&
        relevant.every((l) => l.trim().isNotEmpty && _hasFormat(l, format));

    var number = 0;
    final newLines = [
      for (final line in lines)
        if (!counts(line))
          line
        else if (remove)
          _stripPrefix(line)
        else
          _withPrefix(line, switch (format) {
            LineFormat.bullet => '- ',
            LineFormat.numbered => '${++number}. ',
            LineFormat.quote => '> ',
          }),
    ];
    final block = newLines.join('\n');

    value = TextEditingValue(
      text: t.replaceRange(start, end, block),
      selection: single
          ? TextSelection.collapsed(offset: start + block.length)
          : TextSelection(
              baseOffset: start, extentOffset: start + block.length),
    );
  }

  bool _hasFormat(String line, LineFormat format) => switch (format) {
        LineFormat.bullet => RegExp(r'^\s*[-*] ').hasMatch(line),
        LineFormat.numbered => RegExp(r'^\s*\d+\. ').hasMatch(line),
        LineFormat.quote => RegExp(r'^\s*> ').hasMatch(line),
      };

  String _stripPrefix(String line) =>
      line.replaceFirstMapped(_anyPrefix, (m) => m.group(1)!);

  String _withPrefix(String line, String prefix) {
    final stripped = _stripPrefix(line);
    final indent = RegExp(r'^\s*').stringMatch(stripped) ?? '';
    return '$indent$prefix${stripped.substring(indent.length)}';
  }
}
