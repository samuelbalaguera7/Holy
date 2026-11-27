import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../utils/markdown_utils.dart';
import '../markdown/markdown_view.dart';

/// Un elemento del texto de un capítulo: un subtítulo o un bloque
/// (párrafo, lista o cita).
sealed class BookItem {
  const BookItem();
}

class BookHeading extends BookItem {
  const BookHeading(this.level, this.text);
  final int level;
  final String text;
}

class BookBlock extends BookItem {
  const BookBlock(this.block);
  final MdBlock block;
}

final _heading = RegExp(r'^(#{1,6})\s+(.+?)\s*#*\s*$');

/// Divide el texto del capítulo en elementos. Se hace UNA vez por capítulo.
List<BookItem> parseBookItems(String content) {
  final items = <BookItem>[];
  final pending = <String>[];
  void flush() {
    if (pending.isEmpty) return;
    for (final b in parseMarkdownBlocks(pending.join('\n'))) {
      items.add(BookBlock(b));
    }
    pending.clear();
  }

  for (final line in content.split('\n')) {
    final m = _heading.firstMatch(line);
    if (m != null) {
      flush();
      items.add(BookHeading(m.group(1)!.length, m.group(2)!));
    } else {
      pending.add(line);
    }
  }
  flush();
  return items;
}

/// Dibuja un elemento con la tipografía de lectura (la misma de la Biblia).
class BookItemView extends StatelessWidget {
  const BookItemView(this.item, {super.key});

  final BookItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = ReadingStyle.of(context);
    final base = reading.apply(theme.textTheme.bodyLarge!);
    final brightness = theme.brightness;

    Widget rich(String text, TextStyle style) =>
        Text.rich(MarkdownView.spansFor(text, brightness), style: style);

    switch (item) {
      case BookHeading(:final level, :final text):
        final scale = switch (level) { 1 => 1.35, 2 => 1.2, _ => 1.08 };
        return Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 10),
          child: rich(
            text,
            base.copyWith(
              fontSize: reading.fontSize * scale,
              fontWeight: FontWeight.bold,
              height: 1.3,
              color: theme.colorScheme.primary,
            ),
          ),
        );
      case BookBlock(:final block):
        final child = switch (block.type) {
          // En un libro las líneas de un párrafo forman un solo texto corrido.
          MdBlockType.paragraph => rich(block.lines.join(' '), base),
          MdBlockType.bullet || MdBlockType.numbered => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < block.lines.length; j++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 30,
                          child: Text(
                            block.type == MdBlockType.bullet
                                ? '•'
                                : '${block.start + j}.',
                            style: base,
                          ),
                        ),
                        Expanded(child: rich(block.lines[j], base)),
                      ],
                    ),
                  ),
              ],
            ),
          MdBlockType.quote => Container(
              padding: const EdgeInsets.only(left: 14),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: theme.colorScheme.primary, width: 3),
                ),
              ),
              child: rich(
                block.lines.join(' '),
                base.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        };
        return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
    }
  }
}
