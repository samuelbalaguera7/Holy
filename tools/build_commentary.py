#!/usr/bin/env python3
"""
Convierte el Comentario de Matthew Henry (texto extraído de PDF) al formato
de la app: assets/data/commentary.json

Uso (desde la raíz del proyecto):
    python3 tools/build_commentary.py ruta/comentario_biblico_Matthew_Henry.md

Estructura del texto de origen:
    LIBRO                      (ej. "GÉNESIS", "PRIMERA DE SAMUEL")
      introducción del libro
    CAPÍTULO I / SALMO I       (los libros de 1 capítulo no lo tienen)
      Versículos 1, 2. ...     (resumen del capítulo)
      Vv. 1, 2. texto...       (comentario de un pasaje)

Formato de salida (compacto):
    { "intros":   [[libro, texto], ...],
      "chapters": [[libro, capítulo, resumen], ...],
      "sections": [[libro, capítulo, desde, hasta, texto], ...] }
"""
import collections
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BIBLE = ROOT / "assets" / "data" / "bible.json"
OUTPUT = ROOT / "assets" / "data" / "commentary.json"

BOOKS = ["GÉNESIS", "ÉXODO", "LEVÍTICO", "NÚMEROS", "DEUTERONOMIO", "JOSUÉ",
         "JUECES", "RUT", "PRIMERA DE SAMUEL", "SEGUNDA DE SAMUEL",
         "PRIMERA DE REYES", "SEGUNDA DE REYES", "PRIMERA DE CRÓNICAS",
         "SEGUNDA DE CRÓNICAS", "ESDRAS", "NEHEMÍAS", "ESTER", "JOB", "SALMOS",
         "PROVERBIOS", "ECLESIASTÉS", "CANTAR DE LOS CANTARESDE", "ISAÍAS",
         "JEREMÍAS", "LAMENTACIONES", "EZEQUIEL", "DANIEL", "OSEAS", "JOEL",
         "AMÓS", "ABDÍAS", "JONÁS", "MIQUEAS", "NAHUM", "HABACUC", "SOFONÍAS",
         "HAGEO", "ZACARÍAS", "MALAQUÍAS", "MATEO", "MARCOS", "LUCAS", "JUAN",
         "HECHOS", "ROMANOS", "PRIMERA DE CORINTIOS", "SEGUNDA DE CORINTIOS",
         "GÁLATAS", "EFESIOS", "FILIPENSES", "COLOSENSES",
         "PRIMERA DE TESALONICENSES", "SEGUNDA DE TESALONICENSES",
         "PRIMERA DE TIMOTEO", "SEGUNDA DE TIMOTEO", "TITO", "FILEMÓN",
         "HEBREOS", "SANTIAGO", "PRIMERA DE PEDRO", "SEGUNDA DE PEDRO",
         "PRIMERA DE JUAN", "SEGUNDA DE JUAN", "TERCERA DE JUAN", "JUDAS",
         "APOCALIPSIS"]
BOOK_ID = {name: i + 1 for i, name in enumerate(BOOKS)}
IGNORED = {"EL ANTIGUO TESTAMENTO", "EL NEUVO TESTAMENTO", "FIN", "SALOMÓN"}

CHAPTER = re.compile(r"^(?:CAPÍTULO|SALMO)\s+([IVXLC]+)$")
OUTLINE = re.compile(r"^Versículos?\s", re.IGNORECASE)
SECTION = re.compile(r"^Vv?\.\s*([\d ,—–\-y]+?)\.\s*(.*)$")
FOOTNOTE = re.compile(r"^\d+ ([A-ZÁÉÍÓÚÑ])$")      # "1 E" + "l hebreo..."
SEPARATOR = re.compile(r"^[—\-_]{4,}$")
QUOTES = str.maketrans({"―": "“", "‖": "”", "‗": "‘", "‘": "’"})


def roman(text):
    values = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100}
    total = 0
    for a, b in zip(text, text[1:] + " "):
        v = values[a]
        total += -v if b != " " and values.get(b, 0) > v else v
    return total


def verse_range(label):
    numbers = [int(n) for n in re.findall(r"\d+", label)]
    return min(numbers), max(numbers)


class Block:
    """Acumula líneas cortadas del PDF y reconstruye los párrafos."""

    def __init__(self):
        self.paragraphs = [[]]

    def add(self, line):
        self.paragraphs[-1].append(line)
        # Línea corta que termina una oración = fin de párrafo.
        if len(line) < 85 and re.search(r"[.!?:”’)]$", line):
            self.paragraphs.append([])

    def text(self):
        parts = [" ".join(p).strip() for p in self.paragraphs if p]
        return "\n\n".join(re.sub(r"\s+", " ", p) for p in parts if p)


def main(source):
    verses = json.loads(BIBLE.read_text("utf-8"))["verses"]
    max_verse = collections.defaultdict(int)
    chapter_count = collections.defaultdict(int)
    for b, c, v, _ in verses:
        max_verse[(b, c)] = max(max_verse[(b, c)], v)
        chapter_count[b] = max(chapter_count[b], c)

    lines = Path(source).read_text("utf-8").replace("\r\n", "\n").split("\n")
    intros, chapters, sections = {}, {}, []
    book = chapter = None
    kind = None          # "intro" | "outline" | "section"
    block = Block()
    current_range = None
    warnings = []

    def flush():
        nonlocal block
        text = block.text().translate(QUOTES)
        if text:
            if kind == "intro":
                intros[book] = text
            elif kind == "outline":
                chapters[(book, chapter)] = text
            elif kind == "section":
                start, end = current_range
                last = max_verse.get((book, chapter), end)
                start, end = max(1, min(start, last)), min(end, last)
                sections.append([book, chapter, start, max(start, end), text])
        block = Block()

    i = 0
    while i < len(lines):
        line = lines[i].strip()
        i += 1
        if not line or SEPARATOR.match(line) or line in IGNORED:
            continue
        if line in BOOK_ID:
            flush()
            book, chapter, kind = BOOK_ID[line], None, "intro"
            continue
        m = CHAPTER.match(line)
        if m:
            flush()
            chapter, kind = roman(m.group(1)), None
            continue
        # El resumen va justo después de "CAPÍTULO X" (o tras la introducción
        # en los libros de un solo capítulo).
        if OUTLINE.match(line) and (kind is None or chapter is None):
            flush()
            if chapter is None:
                chapter = 1   # libro de un solo capítulo
            kind = "outline"
            block.add(line)
            continue
        m = SECTION.match(line)
        if m and chapter is not None:
            flush()
            kind, current_range = "section", verse_range(m.group(1))
            block.add(f"{m.group(2)}")
            continue
        m = FOOTNOTE.match(line)
        if m and i < len(lines):
            # Nota al pie con letra capitular separada: se une a su texto.
            block.paragraphs.append([f"Nota: {m.group(1)}{lines[i].strip()}"])
            block.paragraphs.append([])
            i += 1
            continue
        if kind is None and chapter is not None:
            # Capítulo sin divisiones "Vv.": el comentario cubre el capítulo entero.
            kind = "section"
            current_range = (1, max_verse.get((book, chapter), 1))
        if kind is None:
            warnings.append(f"Texto sin sección en {book}:{chapter}: {line[:60]}")
            continue
        block.add(line)
    flush()

    validate(intros, chapters, sections, chapter_count, warnings)
    payload = {
        "_fuente": "Comentario de Matthew Henry (versión concisa en español). "
                   "Generado por tools/build_commentary.py",
        "intros": [[b, t] for b, t in sorted(intros.items())],
        "chapters": [[b, c, t] for (b, c), t in sorted(chapters.items())],
        "sections": sections,
    }
    OUTPUT.write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")),
                      encoding="utf-8")
    print(f"OK: {len(intros)} introducciones, {len(chapters)} capítulos, "
          f"{len(sections)} secciones -> {OUTPUT} ({OUTPUT.stat().st_size / 1e6:.1f} MB)")


def validate(intros, chapters, sections, chapter_count, warnings):
    for w in warnings[:10]:
        print("Aviso:", w)
    missing = [(b, c) for b in range(1, 67) for c in range(1, chapter_count[b] + 1)
               if (b, c) not in chapters and not any(s[0] == b and s[1] == c for s in sections)]
    if missing:
        print(f"Aviso: {len(missing)} capítulos sin comentario: {missing[:10]}")
    bad = [s[:4] for s in sections if s[1] > chapter_count[s[0]]]
    assert not bad, f"Capítulos fuera de rango: {bad[:5]}"
    assert len(intros) >= 60, f"Pocas introducciones: {len(intros)}"


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
