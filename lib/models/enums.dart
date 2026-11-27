// Enumeraciones compartidas por la base de datos y la interfaz.
//
// Drift guarda estos valores por su NOMBRE (columna TEXT) gracias a
// ENUMNAME(...) en los archivos .drift. Por eso:
//   - NUNCA renombres un valor existente: rompería los datos guardados
//     y los respaldos ya exportados.
//   - Agregar valores nuevos SÍ es seguro.

/// Testamento al que pertenece un libro de la Biblia.
enum Testament { oldTestament, newTestament }

/// Tipo de sección de notas.
enum SectionType {
  /// Sección fija ligada a un libro de la Biblia (se crean las 66 al iniciar).
  book,

  /// Sección creada por el usuario ("Sermones", "Estudios de grupo"...).
  custom,
}

/// Colores de resaltado.
///
/// Se guarda la CLAVE del color, no el valor hexadecimal. Así el tema
/// (claro u oscuro) decide el tono exacto y el texto siempre es legible.
enum HighlightColor { yellow, green, blue, pink, orange, purple }

/// Estado de una petición de oración.
enum PrayerStatus { pending, answered }

/// Idioma original de una palabra del diccionario.
/// Incluye arameo porque partes de Daniel y Esdras están en ese idioma
/// (y el diccionario Strong las cataloga aparte).
enum OriginalLanguage { hebrew, aramaic, greek }
