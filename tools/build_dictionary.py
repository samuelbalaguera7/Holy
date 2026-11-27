#!/usr/bin/env python3
"""
Genera assets/data/dictionary.json a partir de:

  1. tools/dictionary_es.json  -> palabras en español (escritas para la app)
  2. Strong (1890, dominio público), versión JSON de OpenScriptures
     https://github.com/openscriptures/strongs  (CC-BY-SA)
     -> palabra original, transliteración y pronunciación
  3. Textos etiquetados de STEPBible (TAHOT/TAGNT, CC BY 4.0)
     https://github.com/STEPBible/STEPBible-Data
     -> versículos donde aparece cada número de Strong

Uso (desde la raíz del proyecto):
  python3 tools/build_dictionary.py RUTA/strongs "RUTA/STEPBible-Data/Translators Amalgamated OT+NT"

Para agregar palabras: añádelas a tools/dictionary_es.json, vuelve a
ejecutar este script y sube dictionaryContentVersion en
lib/services/content_import_service.dart.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPANISH = ROOT / "tools" / "dictionary_es.json"
BIBLE = ROOT / "assets" / "data" / "bible.json"
OUTPUT = ROOT / "assets" / "data" / "dictionary.json"

# Orden canónico de los archivos de STEPBible (de Génesis a Apocalipsis).
STEP_FILES = ["TAHOT Gen-Deu", "TAHOT Jos-Est", "TAHOT Job-Sng",
              "TAHOT Isa-Mal", "TAGNT Mat-Jhn", "TAGNT Act-Rev"]

REF = re.compile(r"^([1-3]?[A-Za-z]+)\.(\d+)\.(\d+)[#(]")
STRONG = re.compile(r"\b([HG])0*(\d+)")


def load_js_dictionary(path):
    """Los archivos de OpenScriptures son JS: var x = {...}; se extrae el JSON."""
    text = path.read_text(encoding="utf-8")
    return json.loads(text[text.index("{"): text.rindex("}") + 1])


def collect_links(step_dir, wanted, valid_verses):
    """Devuelve {strong: set(verse_id)} solo para los números buscados."""
    links = {s: set() for s in wanted}
    book_ids = {}
    for prefix in STEP_FILES:
        path = next(Path(step_dir).glob(prefix + "*.txt"))
        with path.open(encoding="utf-8") as f:
            for line in f:
                m = REF.match(line)
                if not m:
                    continue
                abbr = m.group(1)
                if abbr not in book_ids:
                    book_ids[abbr] = len(book_ids) + 1  # orden de aparición
                verse_id = (book_ids[abbr] * 1000000 + int(m.group(2)) * 1000
                            + int(m.group(3)))
                if verse_id not in valid_verses:
                    continue  # diferencia de numeración con la RV1909
                for lang, number in STRONG.findall(line):
                    key = f"{lang}{number}"
                    if key in links:
                        links[key].add(verse_id)
    assert len(book_ids) == 66, f"Se esperaban 66 libros, hay {len(book_ids)}"
    return links


def main(strongs_dir, step_dir):
    spanish = {k: v for k, v in json.loads(SPANISH.read_text("utf-8")).items()
               if not k.startswith("_")}
    hebrew = load_js_dictionary(Path(strongs_dir) / "hebrew" / "strongs-hebrew-dictionary.js")
    greek = load_js_dictionary(Path(strongs_dir) / "greek" / "strongs-greek-dictionary.js")

    valid = {b * 1000000 + c * 1000 + v
             for b, c, v, _ in json.loads(BIBLE.read_text("utf-8"))["verses"]}
    links = collect_links(step_dir, spanish.keys(), valid)

    entries = []
    for i, (strong, (word, meaning, definition)) in enumerate(spanish.items(), 1):
        source = (hebrew if strong.startswith("H") else greek).get(strong)
        if source is None:
            sys.exit(f"ERROR: {strong} no existe en el Strong")
        entries.append({
            "id": i,
            "spanish_word": word,
            "original_word": source["lemma"],
            "language": "hebrew" if strong.startswith("H") else "greek",
            "transliteration": source.get("xlit") or source.get("translit"),
            # La pronunciación del Strong usa fonética inglesa; se omite.
            "pronunciation": None,
            "strong_number": strong,
            "meaning": meaning,
            "definition": definition,
            "verses": sorted(links[strong]),
        })
        if not links[strong]:
            print(f"Aviso: {strong} ({word}) sin versículos enlazados")

    payload = {
        "_fuente": "Strong (1890, dominio público) vía OpenScriptures; "
                   "enlaces a versículos: STEPBible.org (CC BY 4.0); "
                   "textos en español propios de la app.",
        "entries": entries,
    }
    OUTPUT.write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")),
                      encoding="utf-8")
    total = sum(len(e["verses"]) for e in entries)
    print(f"OK: {len(entries)} palabras, {total} enlaces -> {OUTPUT} "
          f"({OUTPUT.stat().st_size / 1e6:.1f} MB)")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
