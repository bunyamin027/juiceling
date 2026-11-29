package com.kahramanapp.juiceling

import android.app.WallpaperManager
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        intent?.getStringExtra(EXTRA_ACTION)?.let { pending = it }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takePending" -> {
                        result.success(pending)
                        pending = null
                    }
                    "startService" -> {
                        ChargeService.start(this@MainActivity)
                        result.success(null)
                    }
                    "stopService" -> {
                        ChargeService.stop(this@MainActivity)
                        result.success(null)
                    }
                    "canDrawOverlays" -> result.success(Settings.canDrawOverlays(this@MainActivity))
                    "requestOverlay" -> {
                        startActivity(
                            Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        result.success(null)
                    }
                    "setLiveWallpaper" -> {
                        val intent = Intent(WallpaperManager.ACTION_CHANGE_LIVE_WALLPAPER).putExtra(
                            WallpaperManager.EXTRA_LIVE_WALLPAPER_COMPONENT,
                            ComponentName(this@MainActivity, JuicelingWallpaperService::class.java)
                        )
                        val ok = runCatching { startActivity(intent) }.isSuccess ||
                            runCatching { startActivity(Intent(WallpaperManager.ACTION_LIVE_WALLPAPER_CHOOSER)) }.isSuccess
                        result.success(ok)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val action = intent.getStringExtra(EXTRA_ACTION) ?: return
        val ch = channel
        if (ch != null) ch.invokeMethod("action", action) else pending = action
    }

    companion object {
        const val CHANNEL = "juiceling/automation"
        const val EXTRA_ACTION = "juiceling_action"
        var pending: String? = null
    }
}
