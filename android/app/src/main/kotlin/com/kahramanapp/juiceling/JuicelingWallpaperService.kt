package com.kahramanapp.juiceling

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.opengl.GLSurfaceView
import android.os.BatteryManager
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder

/** Live wallpaper that draws the world selected in the app, reacting to battery level and tilt. */
class JuicelingWallpaperService : WallpaperService() {
    override fun onCreateEngine(): Engine = WorldEngine()

    inner class WorldEngine : Engine(), SensorEventListener {
        private val handler = Handler(Looper.getMainLooper())
        private lateinit var view: WallpaperGLView
        private lateinit var renderer: WorldRenderer
        private var visible = false
        private var lastBatteryRead = 0L

        private val tick = object : Runnable {
            override fun run() {
                if (!visible) return
                val now = System.currentTimeMillis()
                if (now - lastBatteryRead > 30_000) readBattery()
                view.requestRender()
                handler.postDelayed(this, frameDelay())
            }
        }

        inner class WallpaperGLView(context: Context) : GLSurfaceView(context) {
            override fun getHolder(): SurfaceHolder = surfaceHolder
            fun destroy() = super.onDetachedFromWindow()
        }

        override fun onCreate(surfaceHolder: SurfaceHolder) {
            super.onCreate(surfaceHolder)
            // Render at half resolution; the compositor scales it up (keeps the GPU and battery cool).
            val dm = resources.displayMetrics
            // Not allowed for the real (non-preview) wallpaper on newer Android: it throws.
            if (isPreview) runCatching { surfaceHolder.setFixedSize(dm.widthPixels / 2, dm.heightPixels / 2) }
            renderer = WorldRenderer(this@JuicelingWallpaperService)
            view = WallpaperGLView(this@JuicelingWallpaperService).apply {
                setEGLContextClientVersion(3)
                preserveEGLContextOnPause = true
                setRenderer(renderer)
                renderMode = GLSurfaceView.RENDERMODE_WHEN_DIRTY
            }
            readBattery()
        }

        override fun onVisibilityChanged(isVisible: Boolean) {
            visible = isVisible
            val sm = getSystemService(SensorManager::class.java)
            if (isVisible) {
                renderer.reload()
                readBattery()
                view.onResume()
                sm?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)?.let {
                    sm.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
                }
                handler.removeCallbacks(tick)
                handler.post(tick)
            } else {
                handler.removeCallbacks(tick)
                sm?.unregisterListener(this)
                view.onPause()
            }
        }

        override fun onDestroy() {
            handler.removeCallbacks(tick)
            getSystemService(SensorManager::class.java)?.unregisterListener(this)
            view.destroy()
            super.onDestroy()
        }

        /** 30 fps normally, 15 fps in battery saver. */
        private fun frameDelay(): Long {
            val pm = getSystemService(PowerManager::class.java)
            return if (pm?.isPowerSaveMode == true) 66L else 33L
        }

        private fun readBattery() {
            lastBatteryRead = System.currentTimeMillis()
            val i: Intent? = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            val level = i?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
            val scale = i?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
            if (level >= 0 && scale > 0) renderer.charge = level.toFloat() / scale
        }

        override fun onSensorChanged(e: SensorEvent) {
            val tx = (-e.values[0] / 9.8f).coerceIn(-1f, 1f)
            val ty = (e.values[2] / 9.8f - 0.5f).coerceIn(-1f, 1f)
            renderer.tiltX += (tx - renderer.tiltX) * 0.15f
            renderer.tiltY += (ty - renderer.tiltY) * 0.15f
        }

        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
    }
}
