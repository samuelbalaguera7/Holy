package com.devocionales.devocionales

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/**
 * Holy:
 *  - recibe los archivos .holy (notas compartidas) que se abren con la app;
 *  - abre el selector de archivos del sistema para cargar libros (.md) y
 *    respaldos (.json), sin paquetes extra.
 * Todo pasa por el canal "holy/shared_file".
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: String? = null
    private var pickResult: MethodChannel.Result? = null

    companion object {
        private const val PICK_TEXT = 4107
        private const val MAX_PICK_BYTES = 20 * 1024 * 1024
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "holy/shared_file").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialFile" -> {
                        result.success(pending)
                        pending = null
                    }
                    "pickTextFile" -> pickTextFile(result)
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) pending = readSharedFile(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val text = readSharedFile(intent) ?: return
        val ch = channel
        if (ch != null) ch.invokeMethod("onFile", text) else pending = text
    }

    /** Abre el selector de archivos; devuelve {name, text} o null si se cancela. */
    private fun pickTextFile(result: MethodChannel.Result) {
        if (pickResult != null) {
            result.error("busy", "Ya hay un selector abierto", null)
            return
        }
        pickResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
        }
        try {
            startActivityForResult(intent, PICK_TEXT)
        } catch (e: Exception) {
            pickResult = null
            result.error("no_picker", "No hay selector de archivos", null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK_TEXT) return
        val result = pickResult ?: return
        pickResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        // Leer en otro hilo: un libro grande no congela la pantalla.
        Thread {
            try {
                val name = displayName(uri)
                val text = readText(uri, MAX_PICK_BYTES)
                runOnUiThread {
                    if (text == null) {
                        result.error("too_big", "El archivo es demasiado grande (máx. 20 MB)", null)
                    } else {
                        result.success(mapOf("name" to name, "text" to text))
                    }
                }
            } catch (e: Exception) {
                runOnUiThread { result.error("read", e.message ?: "No se pudo leer", null) }
            }
        }.start()
    }

    private fun displayName(uri: Uri): String {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { c -> if (c.moveToFirst()) return c.getString(0) ?: "archivo" }
        return uri.lastPathSegment ?: "archivo"
    }

    /** Texto UTF-8 del archivo; null si pasa de [max] bytes. */
    private fun readText(uri: Uri, max: Int): String? {
        val input = contentResolver.openInputStream(uri) ?: return null
        return input.use { stream ->
            val out = ByteArrayOutputStream()
            val buffer = ByteArray(64 * 1024)
            var total = 0
            while (true) {
                val n = stream.read(buffer)
                if (n < 0) break
                total += n
                if (total > max) return null
                out.write(buffer, 0, n)
            }
            out.toString("UTF-8")
        }
    }

    /** Lee el archivo recibido (máximo 2 MB). null si no hay archivo. */
    private fun readSharedFile(intent: Intent?): String? {
        if (intent == null) return null
        val uri: Uri? = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND ->
                if (Build.VERSION.SDK_INT >= 33) {
                    intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
                }
            else -> null
        }
        if (uri == null) return null
        return try {
            contentResolver.openInputStream(uri)?.use { input ->
                val out = ByteArrayOutputStream()
                val buffer = ByteArray(16 * 1024)
                var total = 0
                while (true) {
                    val n = input.read(buffer)
                    if (n < 0) break
                    total += n
                    if (total > 2 * 1024 * 1024) return null
                    out.write(buffer, 0, n)
                }
                out.toString("UTF-8")
            }
        } catch (e: Exception) {
            null
        }
    }
}
