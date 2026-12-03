package org.nutrofactor.app

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

/**
 * Restarts [StepTrackerForegroundService] automatically after device reboot or
 * app package replacement whenever always-active step tracking is enabled.
 */
class StepBootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action != Intent.ACTION_BOOT_COMPLETED &&
            action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            return
        }

        val prefs = context.getSharedPreferences(
            StepTrackerForegroundService.PREFS_NAME,
            Context.MODE_PRIVATE,
        )
        val alwaysActiveEnabled = prefs.getBoolean(
            StepTrackerForegroundService.KEY_ALWAYS_ACTIVE_ENABLED,
            false,
        )
        if (!alwaysActiveEnabled) {
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val permissionGranted = context.checkSelfPermission(
                Manifest.permission.ACTIVITY_RECOGNITION,
            ) == PackageManager.PERMISSION_GRANTED
            if (!permissionGranted) {
                return
            }
        }

        val sensitivity = StepTrackerForegroundService.normalizeSensitivity(
            prefs.getString(
                StepTrackerForegroundService.KEY_SENSITIVITY,
                StepTrackerForegroundService.SENSITIVITY_BALANCED,
            ),
        )

        val serviceIntent = Intent(context, StepTrackerForegroundService::class.java).apply {
            this.action = StepTrackerForegroundService.ACTION_START
            putExtra(StepTrackerForegroundService.EXTRA_SENSITIVITY, sensitivity)
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }
        } catch (_: Exception) {
            // Android 12+ OEM background service restrictions must never crash boot receiver.
        }
    }
}
