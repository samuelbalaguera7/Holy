import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Archivo elegido con el selector del sistema.
class PickedTextFile {
  const PickedTextFile(this.name, this.text);
  final String name;
  final String text;

  /// Extensión en minúsculas, sin el punto ("md").
  String get extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }
}

/// Error con un mensaje listo para mostrar.
class FilePickException implements Exception {
  const FilePickException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Recibe los archivos .holy que se abren con la app (desde WhatsApp, el
/// gestor de archivos, Telegram...).
///
/// La parte de Android (MainActivity.kt) lee el archivo y entrega su texto
/// por el canal "holy/shared_file":
///   - getInitialFile: el archivo con el que se abrió la app (o null).
///   - onFile: un archivo que llega con la app ya abierta.
///   - pickTextFile: abre el selector de archivos (libros, respaldos).
abstract final class SharedFileService {
  static const _channel = MethodChannel('holy/shared_file');

  /// Empieza a escuchar. [onFile] recibe el contenido del archivo.
  static Future<void> listen(ValueChanged<String> onFile) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onFile' && call.arguments is String) {
          onFile(call.arguments as String);
        }
      });
      final initial = await _channel.invokeMethod<String>('getInitialFile');
      if (initial != null && initial.isNotEmpty) onFile(initial);
    } on MissingPluginException {
      // MainActivity aún no tiene el canal (falta ejecutar el script).
    } on PlatformException {
      // No se pudo leer el archivo: no hay nada que mostrar.
    }
  }

  /// Abre el selector de archivos del teléfono y devuelve el archivo como
  /// texto (null si se canceló). Lo lee Android en otro hilo (MainActivity).
  static Future<PickedTextFile?> pickTextFile() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw const FilePickException(
          'Cargar archivos solo está disponible en Android.');
    }
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('pickTextFile');
      if (result == null) return null;
      return PickedTextFile(
        '${result['name'] ?? 'archivo'}',
        '${result['text'] ?? ''}',
      );
    } on MissingPluginException {
      throw const FilePickException(
          'Falta configurar Android: ejecuta tools\\configurar_compartir.ps1 '
          'y vuelve a compilar la app.');
    } on PlatformException catch (e) {
      throw FilePickException(e.message ?? 'No se pudo abrir el archivo.');
    }
  }
}
