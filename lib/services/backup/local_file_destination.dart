import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../shared_file_service.dart';
import 'backup_destination.dart';

/// Respaldo como archivo .json compartido por el menú del sistema.
///
/// El archivo se arma en memoria (sin carpetas temporales), así funciona
/// igual en Android y en la web; en el navegador se descarga.
class LocalFileDestination implements BackupDestination {
  @override
  String get label => 'Archivo';

  @override
  Future<bool> save({required String fileName, required String content}) async {
    final result = await SharePlus.instance.share(ShareParams(
      files: [
        XFile.fromData(
          utf8.encode(content),
          name: fileName,
          mimeType: 'application/json',
        ),
      ],
      subject: 'Respaldo de Holy',
    ));
    return result.status != ShareResultStatus.dismissed;
  }

  @override
  Future<String?> load() async {
    // Selector de archivos del sistema (ver MainActivity.kt).
    try {
      final file = await SharedFileService.pickTextFile();
      return file?.text;
    } on FilePickException catch (e) {
      throw UnsupportedError(e.message);
    }
  }
}
