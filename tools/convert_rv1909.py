#!/usr/bin/env python3
"""
Convierte la Reina-Valera 1909 (dominio público) al formato de la app.

Fuente: proyecto scrollmapper/bible_databases (GitHub), archivo
formats/csv/SpaRV.csv, que declara la licencia "Public Domain".

Uso (desde la raíz del proyecto Flutter):
    python3 tools/convert_rv1909.py ruta/a/SpaRV.csv
Genera: assets/data/bible.json

Correcciones que aplica sobre la fuente:
  1. Numeración española: la fuente acomodó el texto a la numeración inglesa
     (KJV). Donde el capítulo español tiene MÁS versículos, los fusionó en el
     último; aquí se vuelven a separar. Donde tiene MENOS, dejó versículos
     vacíos; aquí se descartan porque no existen en la RV1909.
  2. Mayúscula capitular: la edición impresa escribe en mayúsculas la primera
     palabra de cada capítulo ("EN el principio"). Se pasa a escritura normal.
  3. Colofones: las notas finales de las epístolas ("Fué escrita de Roma...")
     no son parte del versículo; se quitan del texto.
El texto bíblico en sí (incluida la ortografía de 1909: "fué", "á") no se toca.
"""
import collections
import csv
import json
import re
import sys
from pathlib import Path

OUTPUT = Path("assets/data/bible.json")
TITLES = Path("assets/data/psalm_titles.json")

# (libro, capítulo, versículo fusionado) -> frases donde empieza cada
# versículo siguiente. El versículo se parte justo antes de cada frase.
SPLITS = {
    (4, 13, 33): ["También vimos allí gigantes"],             # Números 13:33-34
    (4, 30, 16): ["Estas son las ordenanzas"],               # Números 30:16-17
    (9, 24, 22): ["Entonces David juró á Saúl"],             # 1 Samuel 24:22-23
    (18, 39, 30): [                                           # Job 39:30-38
        "Ella habita y está en la piedra",
        "Desde allí acecha la comida",
        "Sus pollos chupan la sangre",
        "A más de eso respondió Jehová",
        "¿Es sabiduría contender",
        "Y respondió Job á Jehová",
        "He aquí que yo soy vil",
        "Una vez hablé",
    ],
    (28, 12, 14): ["Enojado ha Ephraim"],                    # Oseas 12:14-15
    (32, 2, 10): ["Y mandó Jehová al pez"],                  # Jonás 2:10-11
}

# Epístolas de Pablo y Hebreos (Romanos=45 ... Hebreos=58): su último
# versículo termina en "Amén." seguido del colofón.
COLOPHON_BOOKS = range(45, 59)

# Nombres de letras hebreas del Salmo 119: son encabezados, van en mayúsculas.
HEBREW_LETTERS = {"ALEPH", "BETH", "GIMEL", "DALETH", "HE", "VAU", "ZAIN",
                  "CHETH", "TETH", "JOD", "CAPH", "LAMED", "MEM", "NUN",
                  "SAMECH", "AIN", "PE", "TZADDI", "COPH", "RESH", "SIN",
                  "SCHIN", "TAU"}

WORD = re.compile(r"[A-Za-zÁÉÍÓÚÑÜáéíóúñüâîêôûÂÎÊÔÛ]+")


def split_merged(book, chapter, verse, text):
    markers = SPLITS.get((book, chapter, verse))
    if not markers:
        return [(verse, text)]
    parts, rest = [], text
    for marker in markers:
        idx = rest.find(" " + marker)
        if idx < 0:
            sys.exit(f"ERROR: no encontré '{marker}' en {book}:{chapter}:{verse}")
        parts.append(rest[:idx].strip())
        rest = rest[idx + 1:]
    parts.append(rest.strip())
    return [(verse + i, p) for i, p in enumerate(parts)]


CAPS_WORD = re.compile(r"\b[A-ZÁÉÍÓÚÑ]{2,}\b")


def split_psalm_title(text):
    """En la edición impresa el título va antes del versículo 1, y la primera
    palabra del salmo está en MAYÚSCULAS. Esa palabra marca el corte:
    "Salmo de David. JEHOVÁ es mi pastor" -> ("Salmo de David.", "JEHOVÁ es...")."""
    m = CAPS_WORD.search(text)
    if not m:
        return None, text
    cut = m.start()
    while cut > 0 and text[cut - 1] in "¿¡\"'(":
        cut -= 1                       # el "¡" o "¿" es del versículo
    title = text[:cut].strip()
    if not re.search(r"[A-Za-zÁÉÍÓÚÑáéíóúñ]", title):
        return None, text              # p. ej. Salmo 2: "¿POR qué..."
    return title, text[cut:].strip()


def strip_colophon(text):
    idx = text.rfind("Amén.")
    if idx < 0:
        sys.exit(f"ERROR: colofón sin 'Amén.': {text[-80:]}")
    return text[: idx + len("Amén.")]


def build_common_words(texts):
    """Palabras que aparecen mayormente en minúscula a mitad de oración
    (palabras comunes). Todo lo demás se trata como nombre propio."""
    upper, lower = collections.Counter(), collections.Counter()
    for t in texts:
        for w in WORD.findall(t)[1:]:  # la primera palabra siempre va en mayúscula
            if w.isupper() and len(w) > 1:
                continue
            (upper if w[0].isupper() else lower)[w.lower()] += 1
    return {w for w in lower if lower[w] >= upper[w]}


def fix_drop_cap(text, common_words, is_psalm_119=False):
    """Pasa a escritura normal la mayúscula capitular del versículo 1.
    Puede abarcar una o dos palabras seguidas ("DE SIETE años")."""
    matches = list(WORD.finditer(text))
    for i, m in enumerate(matches):
        w = m.group(0)
        if len(w) < 2 or not w.isupper():
            continue
        if is_psalm_119 and w in HEBREW_LETTERS:
            continue
        span = [m]
        nxt = matches[i + 1] if i + 1 < len(matches) else None
        if (nxt and nxt.group(0).isupper() and len(nxt.group(0)) > 1
                and text[m.end():nxt.start()].strip() == ""):
            span.append(nxt)
        for j, sm in enumerate(span):
            word = sm.group(0)
            before = text[: sm.start()].rstrip(" ¿¡\"'(")
            sentence_start = before == "" or before[-1] in ".!?"
            if sentence_start:
                new = word[0] + word[1:].lower()
            elif word.lower() in common_words:
                new = word.lower()
            else:
                new = word[0] + word[1:].lower()  # nombre propio
            text = text[: sm.start()] + new + text[sm.end():]
        return text
    return text


def main(csv_path):
    rows = list(csv.DictReader(open(csv_path, encoding="utf-8")))
    book_names = list(dict.fromkeys(r["Book"] for r in rows))
    assert len(book_names) == 66, f"Se esperaban 66 libros, hay {len(book_names)}"
    book_id = {name: i + 1 for i, name in enumerate(book_names)}

    # Último versículo CON TEXTO de cada libro (en 2 Corintios el último
    # registro de la fuente está vacío).
    last_verse = {}
    for r in rows:
        if r["Text"].strip():
            last_verse[book_id[r["Book"]]] = (int(r["Chapter"]), int(r["Verse"]))

    verses, dropped = [], 0
    for r in rows:
        b, c, v = book_id[r["Book"]], int(r["Chapter"]), int(r["Verse"])
        text = r["Text"].strip()
        if not text:
            dropped += 1
            continue
        if b in COLOPHON_BOOKS and (c, v) == last_verse[b]:
            text = strip_colophon(text)
        for nv, part in split_merged(b, c, v, text):
            verses.append([b, c, nv, part])

    # Títulos de los Salmos (antes de normalizar las mayúsculas).
    titles = {}
    for row in verses:
        if row[0] == 19 and row[2] == 1 and row[1] != 119:
            title, rest = split_psalm_title(row[3])
            if title:
                titles[row[1]] = title
                row[3] = rest

    common = build_common_words(t for *_, t in verses)
    for row in verses:
        if row[2] == 1:
            row[3] = fix_drop_cap(row[3], common, is_psalm_119=row[:2] == [19, 119])

    validate(verses, dropped)
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "_fuente": "Reina-Valera 1909 (dominio público). Generado por tools/convert_rv1909.py",
        "verses": verses,
    }
    OUTPUT.write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")),
                      encoding="utf-8")
    TITLES.write_text(json.dumps({str(k): v for k, v in sorted(titles.items())},
                                 ensure_ascii=False, indent=0), encoding="utf-8")
    print(f"Títulos de Salmos: {len(titles)} -> {TITLES}")
    print(f"OK: {len(verses)} versículos -> {OUTPUT} "
          f"({OUTPUT.stat().st_size / 1e6:.1f} MB); vacíos descartados: {dropped}")


def validate(verses, dropped):
    keys = [(b, c, v) for b, c, v, _ in verses]
    assert len(keys) == len(set(keys)), "Versículos duplicados"
    assert all(t for *_, t in verses), "Hay versículos vacíos"
    assert all(v < 1000 and c < 1000 for _, c, v, _ in verses)
    by_chapter = collections.defaultdict(list)
    for b, c, v, _ in verses:
        by_chapter[(b, c)].append(v)
    for key, vs in by_chapter.items():
        assert sorted(vs) == list(range(1, max(vs) + 1)), f"Huecos en {key}"
    colophon = re.compile(r"(escrita|enviada) de", re.I)
    for b, c, v, t in verses:
        if b in COLOPHON_BOOKS:
            assert not colophon.search(t), f"Colofón sin quitar en {b}:{c}:{v}"


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Uso: python3 tools/convert_rv1909.py ruta/a/SpaRV.csv")
    main(sys.argv[1])
