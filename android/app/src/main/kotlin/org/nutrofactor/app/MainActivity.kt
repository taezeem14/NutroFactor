package org.nutrofactor.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val NATIVE_METHOD_CHANNEL = "org.nutrofactor.app/native"
        private const val STEPS_EVENT_CHANNEL = "org.nutrofactor.app/steps_stream"
        private const val REQUEST_CODE_ACTIVITY_RECOGNITION = 4109
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null

    private var eventSink: EventChannel.EventSink? = null
    private var stepBusListener: ((StepSnapshot) -> Unit)? = null

    private var pendingStartResult: MethodChannel.Result? = null
    private var pendingStartSensitivity: String =
        StepTrackerForegroundService.SENSITIVITY_BALANCED

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val messenger = flutterEngine.dartExecutor.binaryMessenger

        methodChannel = MethodChannel(messenger, NATIVE_METHOD_CHANNEL).apply {
            setMethodCallHandler(::handleMethodCall)
        }

        eventChannel = EventChannel(messenger, STEPS_EVENT_CHANNEL).apply {
            setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    detachStepBusListener()
                    eventSink = events
                    val listener: (StepSnapshot) -> Unit = { snapshot ->
                        mainHandler.post {
                            eventSink?.success(snapshot.toEventMap())
                        }
                    }
                    stepBusListener = listener
                    StepEngineBus.addListener(listener)

                    val current = StepTrackerForegroundService.readTodaySnapshot(applicationContext)
                    if (current.running || current.steps > 0) {
                        mainHandler.post {
                            eventSink?.success(current.toEventMap())
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    detachStepBusListener()
                }
            })
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        detachStepBusListener()
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        eventChannel?.setStreamHandler(null)
        eventChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onDestroy() {
        detachStepBusListener()
        pendingStartResult?.success(false)
        pendingStartResult = null
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_CODE_ACTIVITY_RECOGNITION) return

        val pending = pendingStartResult ?: return
        pendingStartResult = null

        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        if (granted) {
            pending.success(startForegroundStepService(pendingStartSensitivity))
        } else {
            pending.success(false)
        }
    }

    private fun handleMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startAlwaysActiveSteps" -> {
                val sensitivity = StepTrackerForegroundService.normalizeSensitivity(
                    call.argument<String>("sensitivity"),
                )
                handleStartAlwaysActiveSteps(sensitivity, result)
            }

            "stopAlwaysActiveSteps" -> {
                stopForegroundStepService()
                result.success(true)
            }

            "setStepSensitivity" -> {
                val sensitivity = StepTrackerForegroundService.normalizeSensitivity(
                    call.argument<String>("sensitivity"),
                )
                StepTrackerForegroundService.updateSensitivity(applicationContext, sensitivity)
                result.success(true)
            }

            "getNativeTodaySteps" -> {
                val snapshot = StepTrackerForegroundService.readTodaySnapshot(applicationContext)
                result.success(snapshot.toStatusMap())
            }

            "openExternalUrl" -> {
                val url = call.argument<String>("url")?.trim()
                result.success(openExternalUrl(url))
            }

            else -> result.notImplemented()
        }
    }

    private fun handleStartAlwaysActiveSteps(
        sensitivity: String,
        result: MethodChannel.Result,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val permissionGranted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.ACTIVITY_RECOGNITION,
            ) == PackageManager.PERMISSION_GRANTED

            if (!permissionGranted) {
                pendingStartResult?.success(false)
                pendingStartResult = result
                pendingStartSensitivity = sensitivity
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
                    REQUEST_CODE_ACTIVITY_RECOGNITION,
                )
                return
            }
        }

        result.success(startForegroundStepService(sensitivity))
    }

    private fun startForegroundStepService(sensitivity: String): Boolean {
        val normalized = StepTrackerForegroundService.normalizeSensitivity(sensitivity)
        val prefs = applicationContext.getSharedPreferences(
            StepTrackerForegroundService.PREFS_NAME,
            MODE_PRIVATE,
        )
        prefs.edit()
            .putBoolean(StepTrackerForegroundService.KEY_ALWAYS_ACTIVE_ENABLED, true)
            .putString(StepTrackerForegroundService.KEY_SENSITIVITY, normalized)
            .apply()

        val intent = Intent(this, StepTrackerForegroundService::class.java).apply {
            action = StepTrackerForegroundService.ACTION_START
            putExtra(StepTrackerForegroundService.EXTRA_SENSITIVITY, normalized)
        }

        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun stopForegroundStepService() {
        val prefs = applicationContext.getSharedPreferences(
            StepTrackerForegroundService.PREFS_NAME,
            MODE_PRIVATE,
        )
        prefs.edit()
            .putBoolean(StepTrackerForegroundService.KEY_ALWAYS_ACTIVE_ENABLED, false)
            .apply()

        if (StepTrackerForegroundService.isRunning) {
            val stopIntent = Intent(this, StepTrackerForegroundService::class.java).apply {
                action = StepTrackerForegroundService.ACTION_STOP
            }
            try {
                startService(stopIntent)
            } catch (_: Exception) {
                stopService(Intent(this, StepTrackerForegroundService::class.java))
            }
        } else {
            stopService(Intent(this, StepTrackerForegroundService::class.java))
        }
    }

    private fun openExternalUrl(rawUrl: String?): Boolean {
        if (rawUrl.isNullOrBlank()) return false
        return try {
            val uri = Uri.parse(rawUrl)
            val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun detachStepBusListener() {
        stepBusListener?.let { listener ->
            StepEngineBus.removeListener(listener)
        }
        stepBusListener = null
        eventSink = null
    }
}
