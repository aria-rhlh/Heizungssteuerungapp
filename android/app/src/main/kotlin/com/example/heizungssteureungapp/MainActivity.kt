package com.example.heizungssteureungapp

import android.content.pm.ActivityInfo
import android.os.Bundle
import android.view.KeyEvent
import com.folksable.volume_listener.VolumeListenerActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : VolumeListenerActivity() {
    private var consumeKeys: Boolean = true // default: consume on main until Dart changes it

    override fun onCreate(savedInstanceState: Bundle?) {
        requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app/volume_control")
            .setMethodCallHandler { call, result ->
                if (call.method == "setConsumeVolumeKeys") {
                    val consume = call.argument<Boolean>("consume") ?: false
                    consumeKeys = consume
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val handledByPlugin = super.dispatchKeyEvent(event)
        return when (event.keyCode) {
            KeyEvent.KEYCODE_VOLUME_UP, KeyEvent.KEYCODE_VOLUME_DOWN -> if (consumeKeys) true else handledByPlugin
            else -> handledByPlugin
        }
    }
}
