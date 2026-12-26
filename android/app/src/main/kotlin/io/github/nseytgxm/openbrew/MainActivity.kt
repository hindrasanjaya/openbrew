package io.github.nseytgxm.openbrew

import android.media.MediaPlayer
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var player: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "brewcadence/timer")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "awake" -> {
                        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                        if (call.arguments == true) window.addFlags(flag) else window.clearFlags(flag)
                        result.success(null)
                    }
                    "cue" -> {
                        try {
                            if (player == null) {
                                val key = FlutterInjector.instance().flutterLoader()
                                    .getLookupKeyForAsset("assets/step.wav")
                                player = MediaPlayer()
                                assets.openFd(key).use { player?.setDataSource(it) }
                                player?.prepare()
                            }
                            player?.start()
                            result.success(null)
                        } catch (error: Exception) {
                            player?.release()
                            player = null
                            result.error("audio", error.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        player?.release()
        player = null
        super.onDestroy()
    }
}
