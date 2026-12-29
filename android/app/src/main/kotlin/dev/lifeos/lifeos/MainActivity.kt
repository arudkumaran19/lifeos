package dev.lifeos.lifeos

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "dev.lifeos/storage"
    private val stateFileName = "lifeos_state.json"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                val file = File(filesDir, stateFileName)
                when (call.method) {
                    "readState" -> {
                        try {
                            if (file.exists()) {
                                result.success(file.readText(Charsets.UTF_8))
                            } else {
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            result.error("READ_ERROR", e.message, null)
                        }
                    }

                    "writeState" -> {
                        try {
                            val payload = call.argument<String>("payload") ?: ""
                            val tmp = File(filesDir, "$stateFileName.tmp")
                            tmp.writeText(payload, Charsets.UTF_8)
                            tmp.renameTo(file)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("WRITE_ERROR", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
