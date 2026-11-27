import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:devocionales/utils/markdown_utils.dart';
import 'package:devocionales/widgets/markdown/markdown_editing_controller.dart';

void main() {
  group('Bloques', () {
    test('separa párrafos, listas y citas', () {
      final blocks = parseMarkdownBlocks(
          'Hola\nmundo\n\n- uno\n- dos\n\n3. tres\n4. cuatro\n> cita');
      expect(blocks.map((b) => b.type), [
        MdBlockType.paragraph,
        MdBlockType.bullet,
        MdBlockType.numbered,
        MdBlockType.quote,
      ]);
      expect(blocks[0].lines, ['Hola', 'mundo']);
      expect(blocks[2].start, 3);
    });

    test('"**negrita**" al inicio no es una viñeta', () {
      final blocks = parseMarkdownBlocks('**Oración** de la mañana');
      expect(blocks.single.type, MdBlockType.paragraph);
    });
  });

  group('Formato en línea', () {
    test('negrita con cursiva adentro', () {
      final parts = parseInline('**hola *mundo***');
      expect(parts.single.style, MdInlineStyle.bold);
      expect(parts.single.children.last.style, MdInlineStyle.italic);
    });

    test('cursiva con negrita adentro', () {
      final parts = parseInline('*a **b** c*');
      expect(parts.single.style, MdInlineStyle.italic);
      expect(parts.single.children[1].style, MdInlineStyle.bold);
    });

    test('asterisco suelto se deja como texto', () {
      final parts = parseInline('2 * 3 = 6');
      expect(parts.single.style, MdInlineStyle.plain);
    });

    test('texto plano para vista previa', () {
      expect(markdownToPlainText('- **uno**\n> *dos*'), 'uno dos');
    });
  });

  group('Editor', () {
    MarkdownEditingController select(String text, int start, [int? end]) =>
        MarkdownEditingController(text: text)
          ..selection =
              TextSelection(baseOffset: start, extentOffset: end ?? start);

    void pressEnter(MarkdownEditingController c) {
      final pos = c.selection.baseOffset;
      c.value = TextEditingValue(
        text: c.text.replaceRange(pos, pos, '\n'),
        selection: TextSelection.collapsed(offset: pos + 1),
      );
    }

    test('Enter continúa la lista numerada', () {
      final c = select('1. uno', 6);
      pressEnter(c);
      expect(c.text, '1. uno\n2. ');
    });

    test('Enter en un elemento vacío termina la lista', () {
      final c = select('- a\n- ', 6);
      pressEnter(c);
      expect(c.text, '- a\n');
    });

    test('negrita y cursiva se combinan y se quitan', () {
      final c = select('amor de Dios', 0, 4)..toggleBold();
      expect(c.text, '**amor** de Dios');
      c.toggleItalic();
      expect(c.text, '***amor*** de Dios');
      c.toggleBold();
      expect(c.text, '*amor* de Dios');
    });

    test('con el cursor dentro de una palabra se aplica a la palabra', () {
      final c = select('gran amor', 7)..toggleBold();
      expect(c.text, 'gran **amor**');
    });

    test('numera varias líneas y omite las vacías', () {
      final c = select('a\nb\n\nc', 0, 6)
        ..toggleLineFormat(LineFormat.numbered);
      expect(c.text, '1. a\n2. b\n\n3. c');
    });

    test('cambia viñeta por cita', () {
      final c = select('- gracia', 3)..toggleLineFormat(LineFormat.quote);
      expect(c.text, '> gracia');
    });
  });
}
