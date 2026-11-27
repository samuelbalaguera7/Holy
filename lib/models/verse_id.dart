/// Identificador ESTABLE de un versículo con el formato LLCCCVVV:
///
///   Juan 3:16  ->  43 003 016  ->  43003016
///
/// ¿Por qué no un id autoincremental?
/// Resaltados, favoritos y enlaces del diccionario apuntan a versículos.
/// Si el id dependiera del orden de inserción, al actualizar el texto
/// bíblico o al restaurar un respaldo en otro teléfono los ids podrían
/// cambiar y los datos del usuario quedarían apuntando al versículo
/// equivocado. Con este formato el id siempre es el mismo.
///
/// Límites: capítulos y versículos < 1000 (el máximo real es Salmos 150
/// y Salmo 119:176, así que sobra espacio).
abstract final class VerseId {
  static int encode(int book, int chapter, int verse) {
    assert(book >= 1 && book <= 66, 'Libro fuera de rango: $book');
    assert(chapter >= 1 && chapter < 1000, 'Capítulo fuera de rango: $chapter');
    assert(verse >= 1 && verse < 1000, 'Versículo fuera de rango: $verse');
    return book * 1000000 + chapter * 1000 + verse;
  }

  static int bookOf(int id) => id ~/ 1000000;
  static int chapterOf(int id) => (id ~/ 1000) % 1000;
  static int verseOf(int id) => id % 1000;
}
