/// Formas de ordenar las notas dentro de una sección.
enum NoteSort {
  newest('Más recientes primero'),
  oldest('Más antiguas primero'),
  recentlyEdited('Editadas recientemente'),
  title('Por título (A-Z)');

  const NoteSort(this.label);

  /// Texto que se muestra en el menú de orden.
  final String label;
}
