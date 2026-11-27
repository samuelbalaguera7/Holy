/// Lugar donde se guarda o se lee un respaldo.
///
/// La app solo conoce esta interfaz. Hoy existe [LocalFileDestination]
/// (archivo que se comparte o se guarda en el teléfono). Para agregar la
/// nube más adelante basta con crear otra clase que la implemente
/// (por ejemplo GoogleDriveDestination) y registrarla en
/// backupDestinationProvider: el resto de la app no cambia.
abstract interface class BackupDestination {
  /// Nombre visible del destino ("Archivo", "Google Drive"...).
  String get label;

  /// Guarda el respaldo. Devuelve false si el usuario canceló.
  Future<bool> save({required String fileName, required String content});

  /// Devuelve el contenido de un respaldo, o null si el usuario canceló.
  Future<String?> load();
}
