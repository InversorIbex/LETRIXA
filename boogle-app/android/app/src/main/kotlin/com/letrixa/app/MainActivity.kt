package com.letrixa.app

import android.content.Intent
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val TAG = "LETRIXA_NATIVE"
        private const val CHANNEL = "com.letrixa.app/deeplink"

        // En memoria estática del proceso. Persiste entre la captura en
        // onCreate y la consulta posterior desde Dart por MethodChannel.
        @JvmStatic
        var pendingDuelUrl: String? = null
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // CRÍTICO: capturar y vaciar el intent ANTES de super.onCreate().
        // super.onCreate inicia FlutterEngine, que conecta los plugins
        // (app_links + supabase_flutter deep link handler). Si ambos ven un
        // intent VIEW del App Link de duelo en cold start, el arranque del
        // árbol Flutter se cuelga (Android 14 / One UI 6).
        captureAndStripDuelLink(intent)
        super.onCreate(savedInstanceState)
    }

    /**
     * Si el Intent es un App Link de LETRIXA (/duel/<id>, /join/<código> o
     * /friend/<código> en cualquiera de los hosts soportados) guarda la URL en
     * memoria estática y vacía el Intent para que ningún plugin Flutter intente
     * procesarlo. Dart lo recoge luego por MethodChannel.
     *
     * OJO: TODOS los paths de App Link de la app deben listarse aquí. Si falta
     * uno (p.ej. /friend), su intent VIEW NO se vacía y lo procesan a la vez
     * app_links + supabase_flutter, colgando el arranque en cold start
     * (Android 14 / One UI 6) — justamente el bug que este workaround evita.
     *
     * Intencionadamente NO se llama desde onNewIntent: en warm start el plugin
     * app_links recibe el URI por su stream y funciona bien (sólo el cold
     * start cuelga).
     */
    private fun captureAndStripDuelLink(incoming: Intent?) {
        if (incoming == null) return
        if (incoming.action != Intent.ACTION_VIEW) return
        val data = incoming.data ?: return

        val isAppLink = (data.scheme == "https" || data.scheme == "http") &&
            data.host in setOf("letrixa.vercel.app", "www.letrixa.app") &&
            data.pathSegments.firstOrNull() in setOf("duel", "join", "friend")
        if (!isAppLink) return

        val url = data.toString()
        Log.d(TAG, "onCreate VIEW: captured app link -> $url (stripping intent)")
        pendingDuelUrl = url

        // Vaciar el Intent: ni app_links ni supabase_flutter verán el URI.
        incoming.data = null
        incoming.action = Intent.ACTION_MAIN
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "consumePendingDuelUrl" -> {
                        val url = pendingDuelUrl
                        pendingDuelUrl = null
                        Log.d(TAG, "consumePendingDuelUrl -> $url")
                        result.success(url)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
