package com.kahramanapp.juiceling

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Restarts the opt-in charger service after a reboot or app update. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        if (prefs.getBoolean("flutter.auto_start", false)) runCatching { ChargeService.start(context) }
    }
}
