/// Normaliza texto para búsquedas: minúsculas, sin tildes ni diéresis.
///
/// Así "espiritu", "Espíritu" y "ESPÍRITU" encuentran lo mismo.
/// Conserva la "ñ" porque en español cambia la palabra (año / ano).
///
/// Se usa al IMPORTAR el diccionario (columna spanish_word_search) y al
/// BUSCAR (lo que escribe el usuario), para que ambos lados coincidan.
String normalizeForSearch(String input) {
  const replacements = {
    'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a',
    'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
    'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
    'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o',
    'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
  };

  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().trim().runes) {
    // Marcas diacríticas combinadas (tildes escritas como carácter aparte).
    if (rune >= 0x0300 && rune <= 0x036F) continue;
    final char = String.fromCharCode(rune);
    buffer.write(replacements[char] ?? char);
  }
  return buffer.toString();
}
