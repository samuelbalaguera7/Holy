import 'package:flutter/foundation.dart';

/// Datos de una sección listos para mostrar en pantalla.
/// Sirve igual para las secciones de libros y las personalizadas.
@immutable
class SectionSummary {
  const SectionSummary({
    required this.id,
    required this.name,
    required this.noteCount,
    this.bookId,
  });

  final int id;

  /// Nombre visible: el del libro ("Juan") o el que puso el usuario.
  final String name;

  final int noteCount;

  /// Solo para secciones de libros; null en las personalizadas.
  final int? bookId;

  bool get isBookSection => bookId != null;

  /// Los libros 1-39 son del Antiguo Testamento.
  bool get isOldTestament => bookId != null && bookId! <= 39;
}
