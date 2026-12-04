package org.nutrofactor.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ServiceInfo
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.CopyOnWriteArraySet
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.sqrt

/**
 * Immutable step telemetry snapshot shared between [StepTrackerForegroundService]
 * and [MainActivity]'s Flutter channels.
 */
data class StepSnapshot(
    val steps: Int,
    val rawBoot: Int,
    val dateKey: String,
    val source: String,
    val running: Boolean,
) {
    fun toEventMap(): Map<String, Any> = mapOf(
        "steps" to steps,
        "rawBoot" to rawBoot,
        "dateKey" to dateKey,
        "source" to source,
    )

    fun toStatusMap(): Map<String, Any> = mapOf(
        "steps" to steps,
        "rawBoot" to rawBoot,
        "dateKey" to dateKey,
        "source" to source,
        "running" to running,
    )
}

/**
 * In-process thread-safe observer bus delivering live step engine updates to
 * [MainActivity]'s EventChannel without leaking service contexts.
 */
object StepEngineBus {
    private val listeners = CopyOnWriteArraySet<(StepSnapshot) -> Unit>()

    @Volatile
    var latestSnapshot: StepSnapshot? = null
        private set

    fun addListener(listener: (StepSnapshot) -> Unit) {
        listeners.add(listener)
    }

    fun removeListener(listener: (StepSnapshot) -> Unit) {
        listeners.remove(listener)
    }

    fun publish(snapshot: StepSnapshot) {
        latestSnapshot = snapshot
        for (listener in listeners) {
            listener(snapshot)
        }
    }
}

/**
 * Persistent foreground health service providing multi-sensor step fusion:
 * 1. Primary: [Sensor.TYPE_STEP_COUNTER] for zero-drift coprocessor counting.
 * 2. Instant: [Sensor.TYPE_STEP_DETECTOR] at [SensorManager.SENSOR_DELAY_FASTEST]
 *    for step-by-step live UI updates before hardware batch flushes.
 * 3. Fallback / High-Sensitivity Augmentation: [Sensor.TYPE_ACCELEROMETER]
 *    low-pass gravity filter (`alpha = 0.85`) + dynamic peak detection +
 *    3-stride rhythmic cadence gating (`strict` / `balanced` / `high`).
 */
class StepTrackerForegroundService : Service(), SensorEventListener {

    companion object {
        const val CHANNEL_ID = "nutrofactor_step_service"
        const val NOTIFICATION_ID = 4107

        const val PREFS_NAME = "nutro_step_prefs"
        const val KEY_DATE = "nf_native_step_date"
        const val KEY_BASELINE = "nf_native_step_baseline"
        const val KEY_LAST_RAW = "nf_native_step_last_raw"
        const val KEY_OFFSET = "nf_native_step_offset"
        const val KEY_TODAY_STEPS = "nf_native_today_steps"
        const val KEY_ACCEL_STEPS = "nf_native_accel_steps"
        const val KEY_ALWAYS_ACTIVE_ENABLED = "always_active_enabled"
        const val KEY_SENSITIVITY = "nf_native_sensitivity"
        const val KEY_LAST_SOURCE = "nf_native_last_source"

        const val ACTION_START = "org.nutrofactor.app.action.START_STEP_ENGINE"
        const val ACTION_STOP = "org.nutrofactor.app.action.STOP_STEP_ENGINE"
        const val ACTION_UPDATE_SENSITIVITY = "org.nutrofactor.app.action.UPDATE_SENSITIVITY"
        const val EXTRA_SENSITIVITY = "sensitivity"

        const val SENSITIVITY_STRICT = "strict"
        const val SENSITIVITY_BALANCED = "balanced"
        const val SENSITIVITY_HIGH = "high"

        private const val GRAVITY_ALPHA = 0.85f
        private const val THRESHOLD_STRICT = 2.35
        private const val THRESHOLD_BALANCED = 1.85
        private const val THRESHOLD_HIGH = 1.45
        private const val MIN_STRIDE_INTERVAL_MS = 260L
        private const val MAX_STRIDE_INTERVAL_MS = 1400L
        private const val DETECTOR_DEDUP_WINDOW_MS = 320L
        private const val ACCEL_LEAD_EXPIRY_MS = 450L

        private const val NOTIF_STEP_DELTA = 15
        private const val NOTIF_TIME_INTERVAL_MS = 20_000L

        private val stateLock = Any()

        @Volatile
        var isRunning: Boolean = false
            private set

        @Volatile
        private var activeInstance: StepTrackerForegroundService? = null

        fun normalizeSensitivity(raw: String?): String {
            return when (raw?.lowercase(Locale.US)?.trim()) {
                SENSITIVITY_STRICT -> SENSITIVITY_STRICT
                SENSITIVITY_HIGH -> SENSITIVITY_HIGH
                else -> SENSITIVITY_BALANCED
            }
        }

        fun todayDateKey(): String {
            return SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        }

        /**
         * Updates sensitivity on preferences and live service instance if active.
         */
        fun updateSensitivity(context: Context, sensitivity: String) {
            val normalized = normalizeSensitivity(sensitivity)
            val prefs = context.applicationContext.getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
            prefs.edit().putString(KEY_SENSITIVITY, normalized).apply()
            activeInstance?.applySensitivityChange(normalized)
        }

        /**
         * Reads the authoritative daily step snapshot, handling midnight rollover
         * cleanly even if no new sensor tick has fired since 00:00.
         */
        fun readTodaySnapshot(context: Context): StepSnapshot {
            val appContext = context.applicationContext
            val runningService = activeInstance
            if (runningService != null && isRunning) {
                return runningService.getCurrentSnapshot()
            }

            synchronized(stateLock) {
                val prefs = appContext.getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
                val today = todayDateKey()
                val savedDate = prefs.getString(KEY_DATE, null)
                if (savedDate != today) {
                    prefs.edit()
                        .putString(KEY_DATE, today)
                        .putInt(KEY_BASELINE, -1)
                        .putInt(KEY_LAST_RAW, 0)
                        .putInt(KEY_OFFSET, 0)
                        .putInt(KEY_TODAY_STEPS, 0)
                        .putInt(KEY_ACCEL_STEPS, 0)
                        .apply()
                    return StepSnapshot(
                        steps = 0,
                        rawBoot = 0,
                        dateKey = today,
                        source = prefs.getString(KEY_LAST_SOURCE, "Always-Active Fusion")
                            ?: "Always-Active Fusion",
                        running = isRunning,
                    )
                }

                val steps = max(0, prefs.getInt(KEY_TODAY_STEPS, 0))
                val lastRaw = max(0, prefs.getInt(KEY_LAST_RAW, 0))
                val source = prefs.getString(KEY_LAST_SOURCE, "Always-Active Fusion")
                    ?: "Always-Active Fusion"
                return StepSnapshot(
                    steps = steps,
                    rawBoot = lastRaw,
                    dateKey = today,
                    source = source,
                    running = isRunning,
                )
            }
        }
    }

    private lateinit var prefs: SharedPreferences
    private lateinit var notificationManager: NotificationManager
    private lateinit var sensorManager: SensorManager
    private val mainHandler = Handler(Looper.getMainLooper())

    private var stepCounterSensor: Sensor? = null
    private var stepDetectorSensor: Sensor? = null
    private var accelerometerSensor: Sensor? = null

    private var sensorsRegistered = false
    private var wakeLock: PowerManager.WakeLock? = null

    private var sensitivity: String = SENSITIVITY_BALANCED
    private var currentDateKey: String = ""
    private var baseline: Int = -1
    private var lastRaw: Int = 0
    private var offset: Int = 0
    private var todaySteps: Int = 0
    private var detectorSteps: Int = 0
    private var accelSteps: Int = 0
    private var activeSourceLabel: String = "Always-Active Fusion"

    private var lastNotifiedSteps: Int = -1
    private var lastNotificationTimeMs: Long = 0L

    // Accelerometer low-pass filter & 3-stride cadence state
    private val gravity = FloatArray(3)
    private var gravityInitialized = false
    private var prevLinearMag = 0.0
    private var rising = false
    private var peakCandidateMag = 0.0
    private var peakCandidateTimeMs = 0L
    private val cadencePeaks = mutableListOf<Long>()
    private var cadenceLocked = false

    // Fusion anti-double-counting window trackers
    private var lastDetectorEventElapsedMs = 0L
    private var pendingAccelLead = 0
    private var pendingAccelLeadAtMs = 0L

    override fun onCreate() {
        super.onCreate()
        prefs = applicationContext.getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
        notificationManager = getSystemService(NotificationManager::class.java)
        sensorManager = getSystemService(SensorManager::class.java)
        createNotificationChannel()

        synchronized(stateLock) {
            activeInstance = this
            hydrateFromPrefsLocked()
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action

        if (action == ACTION_STOP) {
            prefs.edit().putBoolean(KEY_ALWAYS_ACTIVE_ENABLED, false).apply()
            stopEngineAndForeground()
            return START_NOT_STICKY
        }

        if (intent == null) {
            val enabled = prefs.getBoolean(KEY_ALWAYS_ACTIVE_ENABLED, false)
            if (!enabled) {
                stopSelf()
                return START_NOT_STICKY
            }
        }

        val incomingSensitivity = intent?.getStringExtra(EXTRA_SENSITIVITY)
        if (incomingSensitivity != null) {
            sensitivity = normalizeSensitivity(incomingSensitivity)
            prefs.edit().putString(KEY_SENSITIVITY, sensitivity).apply()
        } else {
            sensitivity = normalizeSensitivity(prefs.getString(KEY_SENSITIVITY, SENSITIVITY_BALANCED))
        }

        if (action == ACTION_UPDATE_SENSITIVITY && isRunning) {
            applySensitivityChange(sensitivity)
            return START_STICKY
        }

        prefs.edit().putBoolean(KEY_ALWAYS_ACTIVE_ENABLED, true).apply()

        val initialSnapshot: StepSnapshot
        synchronized(stateLock) {
            rolloverIfNeededLocked(todayDateKey())
            initialSnapshot = buildSnapshotLocked(running = true)
        }

        val notification = buildNotification(initialSnapshot.steps)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH,
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (_: SecurityException) {
            isRunning = false
            prefs.edit().putBoolean(KEY_ALWAYS_ACTIVE_ENABLED, false).apply()
            stopSelf()
            return START_NOT_STICKY
        }

        isRunning = true
        lastNotifiedSteps = initialSnapshot.steps
        lastNotificationTimeMs = SystemClock.elapsedRealtime()

        registerSensors()
        val updatedSnapshot = getCurrentSnapshot()
        StepEngineBus.publish(updatedSnapshot)

        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        unregisterSensors()
        synchronized(stateLock) {
            isRunning = false
            if (activeInstance === this) {
                activeInstance = null
            }
        }
        super.onDestroy()
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // Accuracy changes do not require re-anchoring cumulative baselines.
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null || event.values.isEmpty()) return

        var snapshotToPublish: StepSnapshot? = null
        synchronized(stateLock) {
            val today = todayDateKey()
            val rolledOver = rolloverIfNeededLocked(today)

            when (event.sensor.type) {
                Sensor.TYPE_STEP_COUNTER -> {
                    val raw = max(0, event.values[0].toInt())
                    handleStepCounterLocked(raw)
                    snapshotToPublish = buildSnapshotLocked(running = isRunning)
                }

                Sensor.TYPE_STEP_DETECTOR -> {
                    val nowMs = SystemClock.elapsedRealtime()
                    handleStepDetectorLocked(nowMs)
                    snapshotToPublish = buildSnapshotLocked(running = isRunning)
                }

                Sensor.TYPE_ACCELEROMETER -> {
                    if (event.values.size >= 3) {
                        val before = todaySteps
                        handleAccelerometerSample(
                            event.values[0],
                            event.values[1],
                            event.values[2],
                        )
                        if (todaySteps != before || rolledOver) {
                            snapshotToPublish = buildSnapshotLocked(running = isRunning)
                        }
                    }
                }
            }

            if (rolledOver && snapshotToPublish == null) {
                snapshotToPublish = buildSnapshotLocked(running = isRunning)
            }
        }

        val snapshot = snapshotToPublish ?: return
        StepEngineBus.publish(snapshot)
        maybeUpdateNotification(snapshot.steps)
    }

    fun getCurrentSnapshot(): StepSnapshot {
        synchronized(stateLock) {
            val rolledOver = rolloverIfNeededLocked(todayDateKey())
            val snap = buildSnapshotLocked(running = isRunning)
            if (rolledOver) {
                StepEngineBus.publish(snap)
                maybeUpdateNotification(snap.steps, force = true)
            }
            return snap
        }
    }

    private fun applySensitivityChange(newSensitivity: String) {
        synchronized(stateLock) {
            sensitivity = normalizeSensitivity(newSensitivity)
            resetAccelerometerStateLocked()
        }
        if (isRunning) {
            registerSensors()
            StepEngineBus.publish(getCurrentSnapshot())
        }
    }

    private fun stopEngineAndForeground() {
        unregisterSensors()
        synchronized(stateLock) {
            isRunning = false
            val finalSnapshot = buildSnapshotLocked(running = false)
            StepEngineBus.publish(finalSnapshot)
        }
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun hydrateFromPrefsLocked() {
        val today = todayDateKey()
        val savedDate = prefs.getString(KEY_DATE, null)
        sensitivity = normalizeSensitivity(prefs.getString(KEY_SENSITIVITY, SENSITIVITY_BALANCED))
        activeSourceLabel = prefs.getString(KEY_LAST_SOURCE, "Always-Active Fusion")
            ?: "Always-Active Fusion"

        if (savedDate == null || savedDate != today) {
            currentDateKey = today
            baseline = -1
            lastRaw = 0
            offset = 0
            todaySteps = 0
            detectorSteps = 0
            accelSteps = 0
            persistStateLocked()
        } else {
            currentDateKey = savedDate
            baseline = prefs.getInt(KEY_BASELINE, -1)
            lastRaw = max(0, prefs.getInt(KEY_LAST_RAW, 0))
            offset = max(0, prefs.getInt(KEY_OFFSET, 0))
            todaySteps = max(0, prefs.getInt(KEY_TODAY_STEPS, 0))
            detectorSteps = todaySteps
            accelSteps = max(0, prefs.getInt(KEY_ACCEL_STEPS, 0))
        }
    }

    private fun rolloverIfNeededLocked(today: String): Boolean {
        if (currentDateKey == today) return false
        currentDateKey = today
        baseline = -1
        lastRaw = 0
        offset = 0
        todaySteps = 0
        detectorSteps = 0
        accelSteps = 0
        pendingAccelLead = 0
        pendingAccelLeadAtMs = 0L
        lastDetectorEventElapsedMs = 0L
        resetAccelerometerStateLocked()
        persistStateLocked()
        return true
    }

    private fun handleStepCounterLocked(raw: Int) {
        val counterSteps: Int
        if (baseline < 0) {
            // Anchor baseline while honoring any instant detector/accel steps walked after midnight.
            baseline = if (raw >= todaySteps) raw - todaySteps else 0
            lastRaw = raw
            counterSteps = offset + max(0, raw - baseline)
        } else if (raw >= lastRaw) {
            if (raw < baseline) {
                baseline = raw
            }
            lastRaw = raw
            counterSteps = offset + max(0, raw - baseline)
        } else {
            // Mid-day device reboot: cumulative hardware counter reset below lastRaw.
            val preRebootSteps = max(todaySteps, offset + max(0, lastRaw - baseline))
            offset = preRebootSteps
            baseline = 0
            lastRaw = raw
            counterSteps = offset + raw
        }

        val reconciled = max(counterSteps, detectorSteps)
        todaySteps = max(todaySteps, reconciled)
        detectorSteps = max(detectorSteps, counterSteps)
        persistStateLocked()
    }

    private fun handleStepDetectorLocked(nowMs: Long) {
        lastDetectorEventElapsedMs = nowMs

        if (pendingAccelLead > 0 && (nowMs - pendingAccelLeadAtMs) <= ACCEL_LEAD_EXPIRY_MS) {
            pendingAccelLead -= 1
            detectorSteps = max(detectorSteps, todaySteps)
            return
        }
        pendingAccelLead = 0

        detectorSteps = max(detectorSteps, todaySteps) + 1
        val counterSteps = currentCounterStepsLocked()
        todaySteps = max(todaySteps, max(counterSteps, detectorSteps))
        persistStateLocked()
    }

    private fun currentCounterStepsLocked(): Int {
        if (baseline < 0) return 0
        return offset + max(0, lastRaw - baseline)
    }

    private fun handleAccelerometerSample(x: Float, y: Float, z: Float) {
        if (!gravityInitialized) {
            gravity[0] = x
            gravity[1] = y
            gravity[2] = z
            gravityInitialized = true
            prevLinearMag = 0.0
            rising = false
            peakCandidateMag = 0.0
            peakCandidateTimeMs = 0L
            return
        }

        gravity[0] = GRAVITY_ALPHA * gravity[0] + (1f - GRAVITY_ALPHA) * x
        gravity[1] = GRAVITY_ALPHA * gravity[1] + (1f - GRAVITY_ALPHA) * y
        gravity[2] = GRAVITY_ALPHA * gravity[2] + (1f - GRAVITY_ALPHA) * z

        val lx = (x - gravity[0]).toDouble()
        val ly = (y - gravity[1]).toDouble()
        val lz = (z - gravity[2]).toDouble()
        val linearMag = sqrt(lx * lx + ly * ly + lz * lz)

        val nowMs = SystemClock.elapsedRealtime()
        if (linearMag > prevLinearMag) {
            rising = true
            peakCandidateMag = linearMag
            peakCandidateTimeMs = nowMs
        } else if (rising && linearMag < prevLinearMag) {
            rising = false
            val threshold = thresholdForSensitivity(sensitivity)
            if (peakCandidateMag >= threshold) {
                processAccelerometerPeakLocked(peakCandidateTimeMs)
            }
        }
        prevLinearMag = linearMag
    }

    private fun processAccelerometerPeakLocked(peakTimeMs: Long) {
        if (cadencePeaks.isEmpty()) {
            cadencePeaks.add(peakTimeMs)
            cadenceLocked = false
            return
        }

        val intervalMs = peakTimeMs - cadencePeaks.last()
        if (intervalMs < MIN_STRIDE_INTERVAL_MS) {
            // Sub-260ms micro-bounce inside the same footstrike: ignore without breaking cadence.
            return
        }
        if (intervalMs > MAX_STRIDE_INTERVAL_MS) {
            // Stride gap > 1.4s: reset 3-stride cadence buffer so isolated bumps never count.
            cadencePeaks.clear()
            cadencePeaks.add(peakTimeMs)
            cadenceLocked = false
            return
        }

        cadencePeaks.add(peakTimeMs)
        while (cadencePeaks.size > 4) {
            cadencePeaks.removeAt(0)
        }

        if (cadencePeaks.size < 4) {
            // Require 3 full stride intervals (4 peaks) to lock rhythmic walking cadence.
            return
        }

        val s1 = cadencePeaks[1] - cadencePeaks[0]
        val s2 = cadencePeaks[2] - cadencePeaks[1]
        val s3 = cadencePeaks[3] - cadencePeaks[2]
        val minInterval = minOf(s1, s2, s3)
        val maxInterval = maxOf(s1, s2, s3)

        val rhythmic = maxInterval <= (minInterval * 2.2).toLong()
        if (!rhythmic) {
            cadenceLocked = false
            cadencePeaks.removeAt(0)
            return
        }

        if (!cadenceLocked) {
            cadenceLocked = true
            creditAccelStepsLocked(count = 3, nowMs = peakTimeMs)
        } else {
            creditAccelStepsLocked(count = 1, nowMs = peakTimeMs)
        }
    }

    private fun creditAccelStepsLocked(count: Int, nowMs: Long) {
        accelSteps += count
        val hasCounter = stepCounterSensor != null
        val hasDetector = stepDetectorSensor != null

        if (!hasCounter && !hasDetector) {
            todaySteps += count
            persistStateLocked()
            return
        }

        if (hasCounter && !hasDetector) {
            todaySteps += count
            persistStateLocked()
            return
        }

        // High-sensitivity augmentation when hardware detector is present:
        // avoid double-counting steps already captured by TYPE_STEP_DETECTOR.
        if ((nowMs - pendingAccelLeadAtMs) > ACCEL_LEAD_EXPIRY_MS) {
            pendingAccelLead = 0
        }
        if ((nowMs - lastDetectorEventElapsedMs) > DETECTOR_DEDUP_WINDOW_MS) {
            todaySteps += count
            pendingAccelLead += count
            pendingAccelLeadAtMs = nowMs
            persistStateLocked()
        }
    }

    private fun thresholdForSensitivity(mode: String): Double {
        return when (mode) {
            SENSITIVITY_STRICT -> THRESHOLD_STRICT
            SENSITIVITY_HIGH -> THRESHOLD_HIGH
            else -> THRESHOLD_BALANCED
        }
    }

    private fun resetAccelerometerStateLocked() {
        gravityInitialized = false
        prevLinearMag = 0.0
        rising = false
        peakCandidateMag = 0.0
        peakCandidateTimeMs = 0L
        cadencePeaks.clear()
        cadenceLocked = false
    }

    private fun persistStateLocked() {
        prefs.edit()
            .putString(KEY_DATE, currentDateKey)
            .putInt(KEY_BASELINE, baseline)
            .putInt(KEY_LAST_RAW, lastRaw)
            .putInt(KEY_OFFSET, offset)
            .putInt(KEY_TODAY_STEPS, todaySteps)
            .putInt(KEY_ACCEL_STEPS, accelSteps)
            .putString(KEY_LAST_SOURCE, activeSourceLabel)
            .apply()
    }

    private fun buildSnapshotLocked(running: Boolean): StepSnapshot {
        return StepSnapshot(
            steps = max(0, todaySteps),
            rawBoot = max(0, lastRaw),
            dateKey = currentDateKey,
            source = activeSourceLabel,
            running = running,
        )
    }

    private fun registerSensors() {
        unregisterSensors()

        stepCounterSensor = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        stepDetectorSensor = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_DETECTOR)
        accelerometerSensor = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

        val hasCounter = stepCounterSensor != null
        val hasDetector = stepDetectorSensor != null

        stepCounterSensor?.let { sensor ->
            sensorManager.registerListener(
                this,
                sensor,
                SensorManager.SENSOR_DELAY_NORMAL,
                mainHandler,
            )
        }
        stepDetectorSensor?.let { sensor ->
            sensorManager.registerListener(
                this,
                sensor,
                SensorManager.SENSOR_DELAY_FASTEST,
                mainHandler,
            )
        }

        val needsAccelFallback = !hasCounter && !hasDetector
        val needsAccelInstantAssist = hasCounter && !hasDetector
        val needsAccelAugment = sensitivity == SENSITIVITY_HIGH
        val shouldUseAccel = accelerometerSensor != null &&
            (needsAccelFallback || needsAccelInstantAssist || needsAccelAugment)

        if (shouldUseAccel) {
            accelerometerSensor?.let { sensor ->
                sensorManager.registerListener(
                    this,
                    sensor,
                    SensorManager.SENSOR_DELAY_GAME,
                    mainHandler,
                )
            }
        }

        if (needsAccelFallback && accelerometerSensor != null) {
            acquireWakeLockIfNeeded()
        }

        synchronized(stateLock) {
            activeSourceLabel = when {
                hasCounter && hasDetector && shouldUseAccel -> "Always-Active Fusion"
                hasCounter && hasDetector -> "Always-Active Fusion"
                hasCounter && shouldUseAccel -> "Hardware + Accel Fusion"
                hasCounter || hasDetector -> "Hardware Step Sensor"
                shouldUseAccel -> "Accelerometer Cadence"
                else -> "Manual Mode"
            }
            persistStateLocked()
        }

        sensorsRegistered = true
    }

    private fun unregisterSensors() {
        if (sensorsRegistered) {
            try {
                sensorManager.unregisterListener(this)
            } catch (_: Exception) {
                // Ignore teardown errors on device shutdown.
            }
            sensorsRegistered = false
        }
        releaseWakeLock()
    }

    private fun acquireWakeLockIfNeeded() {
        try {
            if (wakeLock == null) {
                val powerManager = getSystemService(PowerManager::class.java)
                wakeLock = powerManager?.newWakeLock(
                    PowerManager.PARTIAL_WAKE_LOCK,
                    "NutroFactor::StepEngineWakeLock",
                )?.apply {
                    setReferenceCounted(false)
                }
            }
            if (wakeLock?.isHeld == false) {
                wakeLock?.acquire()
            }
        } catch (_: Exception) {
            // WakeLock failure must not abort foreground step tracking.
        }
    }

    private fun releaseWakeLock() {
        try {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        } catch (_: Exception) {
            // Ignore already-released wake lock.
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "NutroFactor Step Engine",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Persistent low-power step counting service"
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(steps: Int): Notification {
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val formattedSteps = NumberFormat.getIntegerInstance(Locale.US).format(max(0, steps))
        val contentText = "$formattedSteps steps today · Always-active sensor"
        val smallIcon = if (applicationInfo.icon != 0) {
            applicationInfo.icon
        } else {
            android.R.drawable.ic_menu_directions
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_LOW)
        }

        builder
            .setContentTitle("NutroFactor Step Engine")
            .setContentText(contentText)
            .setSmallIcon(smallIcon)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setContentIntent(pendingIntent)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }

        return builder.build()
    }

    private fun maybeUpdateNotification(steps: Int, force: Boolean = false) {
        if (!isRunning) return
        val nowMs = SystemClock.elapsedRealtime()
        val stepDelta = abs(steps - lastNotifiedSteps)
        val elapsed = nowMs - lastNotificationTimeMs

        if (!force &&
            steps == lastNotifiedSteps
        ) {
            return
        }

        if (!force &&
            stepDelta < NOTIF_STEP_DELTA &&
            elapsed < NOTIF_TIME_INTERVAL_MS
        ) {
            return
        }

        lastNotifiedSteps = steps
        lastNotificationTimeMs = nowMs
        try {
            notificationManager.notify(NOTIFICATION_ID, buildNotification(steps))
        } catch (_: SecurityException) {
            // POST_NOTIFICATIONS may be revoked on Android 13+; service continues running.
        }
        NutroHomeWidgetProvider.requestRefresh(applicationContext)
    }
}
