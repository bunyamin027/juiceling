package com.kahramanapp.juiceling

import android.content.Context
import android.opengl.GLES30
import android.opengl.GLSurfaceView
import android.os.SystemClock
import android.util.Log
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.opengles.GL10
import kotlin.math.min
import kotlin.math.sqrt

/** The selected world, written by Flutter into its shared preferences (see lib/core/wallpaper.dart). */
data class WorldConfig(
    val shader: String,
    val palette: FloatArray,
    val variant: Float,
    val motion: Int,
    val rule: Int,
    val exact: Boolean,
) {
    fun amount(c: Float): Float = if (exact) c else when (rule) {
        1 -> 0.35f + 0.65f * c
        2 -> 0.45f + 0.55f * c
        3 -> sqrt(c)
        else -> c
    }

    fun glow(c: Float): Float = when (rule) {
        1 -> 0.2f + 0.8f * c
        3 -> 0.45f + 0.55f * c
        else -> 0.8f + 0.2f * c
    }

    fun speed(c: Float): Float = (0.85f + motion * 0.1f) * (if (rule == 2) 0.3f + 1.7f * c else 1f)

    companion object {
        fun load(ctx: Context): WorldConfig {
            val p = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val hex = (p.getString("flutter.wp_palette", null) ?: "0a1a2e,39e6a0,4fc3ff,b36bff").split(",")
            val pal = FloatArray(12)
            for (i in 0 until 4) {
                val v = hex.getOrNull(i)?.takeLast(6)?.toLongOrNull(16) ?: 0x39e6a0
                pal[i * 3] = ((v shr 16) and 0xff) / 255f
                pal[i * 3 + 1] = ((v shr 8) and 0xff) / 255f
                pal[i * 3 + 2] = (v and 0xff) / 255f
            }
            return WorldConfig(
                shader = p.getString("flutter.wp_shader", null) ?: "battery",
                palette = pal,
                variant = p.getLong("flutter.wp_variant", 0L).toFloat(),
                motion = p.getLong("flutter.wp_motion", 3L).toInt(),
                rule = p.getLong("flutter.wp_rule", 0L).toInt(),
                exact = p.getBoolean("flutter.wp_exact", true),
            )
        }
    }
}

/** Draws one world shader on a full-screen triangle. */
class WorldRenderer(private val ctx: Context) : GLSurfaceView.Renderer {
    @Volatile var charge = 0.5f
    @Volatile var tiltX = 0f
    @Volatile var tiltY = 0f
    @Volatile private var reloadRequested = false

    private var config = WorldConfig.load(ctx)
    private var program = 0
    private var uSize = -1; private var uTime = -1; private var uAmount = -1; private var uGlow = -1
    private var uTilt = -1; private var uVariant = -1
    private val uColors = IntArray(4) { -1 }
    private var width = 1
    private var height = 1
    private var time = 0.0
    private var last = 0L

    fun reload() {
        reloadRequested = true
    }

    override fun onSurfaceCreated(gl: GL10?, cfg: EGLConfig?) {
        build()
    }

    override fun onSurfaceChanged(gl: GL10?, w: Int, h: Int) {
        width = w
        height = h
        GLES30.glViewport(0, 0, w, h)
    }

    override fun onDrawFrame(gl: GL10?) {
        if (reloadRequested) {
            reloadRequested = false
            build()
        }
        val now = SystemClock.uptimeMillis()
        if (last > 0) time += min((now - last) / 1000.0, 0.1) * config.speed(charge)
        last = now
        val p = config.palette
        if (program == 0) {
            GLES30.glClearColor(p[0], p[1], p[2], 1f)
            GLES30.glClear(GLES30.GL_COLOR_BUFFER_BIT)
            return
        }
        GLES30.glUseProgram(program)
        GLES30.glUniform2f(uSize, width.toFloat(), height.toFloat())
        GLES30.glUniform1f(uTime, (time % 3600.0).toFloat())
        GLES30.glUniform1f(uAmount, config.amount(charge))
        GLES30.glUniform1f(uGlow, config.glow(charge))
        GLES30.glUniform2f(uTilt, tiltX, tiltY)
        GLES30.glUniform1f(uVariant, config.variant)
        for (i in 0 until 4) GLES30.glUniform3f(uColors[i], p[i * 3], p[i * 3 + 1], p[i * 3 + 2])
        GLES30.glDrawArrays(GLES30.GL_TRIANGLES, 0, 3)
    }

    private fun build() {
        if (program != 0) GLES30.glDeleteProgram(program)
        program = 0
        config = WorldConfig.load(ctx)
        time = (config.shader.hashCode() and 0xffff) / 655.36
        val fs = runCatching { ctx.assets.open("wallpaper/${config.shader}.frag").bufferedReader().use { it.readText() } }
            .getOrNull() ?: return
        program = link(VERTEX, fs)
        if (program == 0) return
        uSize = GLES30.glGetUniformLocation(program, "uSize")
        uTime = GLES30.glGetUniformLocation(program, "uTime")
        uAmount = GLES30.glGetUniformLocation(program, "uAmount")
        uGlow = GLES30.glGetUniformLocation(program, "uGlow")
        uTilt = GLES30.glGetUniformLocation(program, "uTilt")
        uVariant = GLES30.glGetUniformLocation(program, "uVariant")
        listOf("uBg", "uA", "uB", "uC").forEachIndexed { i, n -> uColors[i] = GLES30.glGetUniformLocation(program, n) }
    }

    private fun compile(type: Int, src: String): Int {
        val s = GLES30.glCreateShader(type)
        GLES30.glShaderSource(s, src)
        GLES30.glCompileShader(s)
        val ok = IntArray(1)
        GLES30.glGetShaderiv(s, GLES30.GL_COMPILE_STATUS, ok, 0)
        if (ok[0] == 0) {
            Log.e(TAG, "shader compile failed: ${GLES30.glGetShaderInfoLog(s)}")
            GLES30.glDeleteShader(s)
            return 0
        }
        return s
    }

    private fun link(vs: String, fs: String): Int {
        val v = compile(GLES30.GL_VERTEX_SHADER, vs)
        val f = compile(GLES30.GL_FRAGMENT_SHADER, fs)
        if (v == 0 || f == 0) return 0
        val p = GLES30.glCreateProgram()
        GLES30.glAttachShader(p, v)
        GLES30.glAttachShader(p, f)
        GLES30.glLinkProgram(p)
        GLES30.glDeleteShader(v)
        GLES30.glDeleteShader(f)
        val ok = IntArray(1)
        GLES30.glGetProgramiv(p, GLES30.GL_LINK_STATUS, ok, 0)
        if (ok[0] == 0) {
            Log.e(TAG, "program link failed: ${GLES30.glGetProgramInfoLog(p)}")
            GLES30.glDeleteProgram(p)
            return 0
        }
        return p
    }

    companion object {
        private const val TAG = "JuicelingWallpaper"
        private const val VERTEX = """#version 300 es
void main() {
  vec2 p = vec2(float((gl_VertexID << 1) & 2), float(gl_VertexID & 2));
  gl_Position = vec4(p * 2.0 - 1.0, 0.0, 1.0);
}
"""
    }
}
