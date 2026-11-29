package com.karma.walk.location

import android.Manifest
import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.location.Location
import android.location.LocationManager
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.location.ActivityRecognition
import com.google.android.gms.location.ActivityTransition
import com.google.android.gms.location.ActivityTransitionRequest
import com.google.android.gms.location.DetectedActivity
import com.google.android.gms.location.FusedLocationProviderClient
import com.google.android.gms.location.LocationCallback
import com.google.android.gms.location.LocationRequest
import com.google.android.gms.location.LocationResult
import com.google.android.gms.location.LocationServices
import com.google.android.gms.tasks.CancellationTokenSource
import com.karma.walk.MainActivity
import com.karma.walk.R
import com.karma.walk.location.LocationRecordRules.Action
import com.karma.walk.location.LocationRecordRules.Phase
import java.util.concurrent.Executor

/**
 * 상시 위치 기록 포그라운드 서비스(type `location`). 받은 점은 [LocationInbox] 에 바로 쓴다 —
 * Flutter 엔진 없이 돈다. 요청 값 · 정지 감지 규칙은 [LocationRecordRules].
 *
 * - 시작: 채널 `start` · 부팅 리시버가 `startForegroundService(ACTION_START)`, 시스템이 죽였다 다시
 *   띄우면(START_STICKY) 인텐트 없이 온다 — 어느 쪽이든 prefs 의 모드로 기록한다.
 * - 정지 감지(평소 + 활동 인식 권한): `STILL` 진입이면 한 점을 `still` 로 남기고 위치 요청을 저전력
 *   감시(watchdog: passive · 15분)로 바꾸고, 이탈이면 요청을 다시 걸고 한 점을 잡는다. 이탈 전환을
 *   놓쳤을 수 있으면 — 감시 위치가 정지 점에서 100m + 정확도보다 멀거나, 정지가 6시간을 넘긴 뒤 앱이
 *   앞에 오면(`status` → [ACTION_RESUME]) — 한 점을 새로 잡아 확인한다. 100m 안이면 `still` 점으로
 *   남기고 정지를 이어 가고(머문 곳이 끊기지 않게), 멀면 이탈로 본다. 단계 · 정지 시각은 prefs 에 둔다.
 * - 위치 요청이 권한 밖의 이유로 실패하면 60초 뒤 다시 건다(그 사이 멈추거나 다시 걸었으면 버린다).
 * - 백그라운드 위치 권한이 사라지면 멈추고 끝난다. prefs 의 켜짐은 그대로라 `status` 는 `blocked`.
 */
class LocationRecordService : Service() {
    companion object {
        private const val TAG = "LocationRecord"
        const val ACTION_START = "com.karma.walk.location.START"
        const val ACTION_STOP = "com.karma.walk.location.STOP"
        const val ACTION_SET_MODE = "com.karma.walk.location.SET_MODE"
        const val ACTION_TRANSITION = "com.karma.walk.location.TRANSITION"

        /** 정지가 너무 길다 — 이탈 전환을 놓쳤다고 보고 다시 움직이는 중으로. 채널 `status` 가 보낸다. */
        const val ACTION_RESUME = "com.karma.walk.location.RESUME"
        const val EXTRA_ENTERED_STILL = "enteredStill"

        private const val CHANNEL_ID = "location_record"
        private const val NOTIFICATION_ID = 5_000_003
        private const val TRANSITION_REQUEST_CODE = 5_000_003

        /** 이 프로세스에서 서비스가 떠 있는지. 채널 `setMode` · 전환 리시버가 본다. */
        @Volatile
        var running: Boolean = false
            private set

        /** 앱이 앞에 있을 때 · 부팅 직후 부른다. 권한 확인은 부르는 쪽이 한다. */
        fun start(context: Context) {
            ContextCompat.startForegroundService(
                context,
                Intent(context, LocationRecordService::class.java).setAction(ACTION_START),
            )
        }

        /** 이미 떠 있는 서비스에 일을 보낸다(앱이 포그라운드 서비스를 가져 시작 제한이 없다). */
        fun send(context: Context, action: String, extras: Intent.() -> Unit = {}) {
            val intent = Intent(context, LocationRecordService::class.java).setAction(action).apply(extras)
            context.startService(intent)
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, LocationRecordService::class.java))
        }

        /**
         * 기록이 끝날 때(채널 `stop` · 알림 [끄기] · 백그라운드 위치 권한이 실제로 없어짐) 마지막 점
         * 자리에 지금 시각 점(`still = 0`)을 남긴다. 앞 점이 없거나 이미 남겼거나, 마지막 점이 너무
         * 오래됐으면(정지 감지 중 움직임 30분 · 정지 감지 꺼짐 12시간) 건너뛴다([LocationRecordRules.stopMarker]).
         */
        @Synchronized
        fun writeStopMarker(context: Context) {
            val marker = LocationRecordRules.stopMarker(
                LocationRecordPrefs.lastSaved(context),
                System.currentTimeMillis(),
                LocationRecordPrefs.phase(context),
                stillDetection = LocationRecordPrefs.mode(context) == LocationRecordRules.MODE_NORMAL &&
                    hasActivityRecognition(context),
            )
            LocationRecordPrefs.clearLastSaved(context)
            if (marker == null) return
            try {
                LocationInbox.get(context).insert(
                    t = marker.timeMs,
                    lat = marker.lat,
                    lng = marker.lng,
                    acc = marker.accuracyM,
                    mode = LocationRecordPrefs.mode(context),
                    still = false,
                )
            } catch (e: Exception) {
                Log.w(TAG, "stop marker insert failed", e)
            }
        }

        /** 10 미만은 위치 권한이 곧 백그라운드 권한이다. */
        fun hasBackgroundPermission(context: Context): Boolean {
            val foreground = granted(context, Manifest.permission.ACCESS_FINE_LOCATION) ||
                granted(context, Manifest.permission.ACCESS_COARSE_LOCATION)
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return foreground
            return foreground && granted(context, Manifest.permission.ACCESS_BACKGROUND_LOCATION)
        }

        /** 10 미만은 Play Services 의 설치 권한이라 늘 있다. */
        fun hasActivityRecognition(context: Context): Boolean {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
            return granted(context, Manifest.permission.ACTIVITY_RECOGNITION)
        }

        fun isLocationOn(context: Context): Boolean {
            val manager = context.getSystemService(LocationManager::class.java) ?: return false
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                manager.isLocationEnabled
            } else {
                manager.isProviderEnabled(LocationManager.GPS_PROVIDER) ||
                    manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
            }
        }

        private fun granted(context: Context, permission: String): Boolean =
            ContextCompat.checkSelfPermission(context, permission) == PackageManager.PERMISSION_GRANTED
    }

    private lateinit var fused: FusedLocationProviderClient
    private lateinit var worker: HandlerThread
    private lateinit var handler: Handler
    private lateinit var executor: Executor

    private lateinit var mainExecutor: Executor
    private lateinit var mainHandler: Handler

    // 상태는 메인 스레드에서만 바꾼다(Task 리스너도 mainExecutor). 점 저장 · 위치 콜백은 worker 스레드라
    // 읽는 값에 @Volatile 을 붙인다.
    @Volatile
    private var mode: String = LocationRecordRules.MODE_NORMAL
    private var intervalSec: Int = LocationRecordRules.DEFAULT_INTERVAL_SEC

    @Volatile
    private var updating = false

    /** 위치 요청을 걸고 멈출 때마다 올린다. 늦게 온 옛 요청의 실패 · 예약된 재시도를 버린다. 메인 스레드. */
    private var updatesGen = 0

    /** 정지 중 감시 요청이 걸려 있는지. 메인 스레드. */
    private var watching = false

    /** 지금 정지의 시작 점. 감시 위치와 거리를 잰다. 정지 점을 못 잡았으면 첫 감시 위치로 채운다. */
    private var stillAnchor: Location? = null

    /** 정지를 끝낼지 확인하려고 한 점을 잡는 중인지. 겹쳐 묻지 않는다. 메인 스레드. */
    private var resumeCheckPending = false

    /** 전환 구독이 성공으로 확인됐는지. 요청 중이거나 실패하면 false. */
    @Volatile
    private var transitionsOn = false

    /** 구독 요청 · 해제마다 올린다. 늦게 온 옛 요청의 결과를 버린다. */
    private var transitionGen = 0
    private var transitionsPending = false

    @Volatile
    private var destroyed = false

    /** 이 인스턴스가 기록 시작 시각(`recordingSince`)을 남겼는지. 메인 스레드. */
    private var recordingMarked = false

    private val callback = object : LocationCallback() {
        override fun onLocationResult(result: LocationResult) {
            for (location in result.locations) save(location, still = false)
        }
    }

    /** 감시 위치는 드물어 메인 루퍼로 받는다. 정지 점과 비교만 하고 inbox 에는 쓰지 않는다. */
    private val watchdogCallback = object : LocationCallback() {
        override fun onLocationResult(result: LocationResult) {
            result.lastLocation?.let(::onWatchdogFix)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        // 이 인스턴스가 포그라운드에 오르기 전까지 옛 기록 시작 시각이 남아 있지 않게 먼저 지운다.
        LocationRecordPrefs.clearRecordingSince(this)
        fused = LocationServices.getFusedLocationProviderClient(this)
        worker = HandlerThread("location-record").also { it.start() }
        handler = Handler(worker.looper)
        executor = Executor { handler.post(it) }
        mainExecutor = ContextCompat.getMainExecutor(this)
        mainHandler = Handler(Looper.getMainLooper())
        // 새 인스턴스는 움직이는 중으로 시작한다 — 죽어 있던 사이의 전환은 버려졌다. 다시 멈추는 건
        // 새 STILL 진입이 한다.
        LocationRecordPrefs.setPhase(
            this,
            LocationRecordRules.phaseOnServiceStart(newInstance = true, saved = LocationRecordPrefs.phase(this)),
        )
        running = true
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                // 알림의 [끄기]: 확인 없이 바로 끈다(다시 켜기 쉬움).
                LocationRecordPrefs.setEnabled(this, false)
                writeStopMarker(this)
                stopSelf()
                return START_NOT_STICKY
            }
            ACTION_TRANSITION -> {
                if (!ensureForeground()) return START_NOT_STICKY
                onTransition(intent.getBooleanExtra(EXTRA_ENTERED_STILL, false))
            }
            ACTION_SET_MODE -> {
                if (!ensureForeground()) return START_NOT_STICKY
                apply()
            }
            ACTION_RESUME -> {
                if (!ensureForeground()) return START_NOT_STICKY
                if (LocationRecordPrefs.phase(this) == Phase.STILL) resumeFromStill()
            }
            // ACTION_START · START_STICKY 재시작(intent == null)
            else -> {
                if (!ensureForeground()) return START_NOT_STICKY
                apply()
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        destroyed = true
        running = false
        LocationRecordPrefs.clearRecordingSince(this)
        mainHandler.removeCallbacksAndMessages(null)
        stopUpdates()
        stopWatchdog()
        stopTransitions()
        worker.quitSafely()
        super.onDestroy()
    }

    /**
     * 켜짐 · 권한을 확인하고 포그라운드로 올린다. `startForegroundService` 로 왔으면 바로 불러야 한다.
     * 꺼졌거나 권한이 없으면 끝낸다(켜짐은 그대로 → `blocked`).
     */
    private fun ensureForeground(): Boolean {
        mode = LocationRecordPrefs.mode(this)
        intervalSec = LocationRecordPrefs.intervalSec(this)
        val allowed = LocationRecordPrefs.enabled(this) && hasBackgroundPermission(this)
        if (allowed) {
            try {
                val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
                } else {
                    0
                }
                ServiceCompat.startForeground(this, NOTIFICATION_ID, notification(), type)
                if (!recordingMarked) {
                    // 새 인스턴스(sticky 재시작 · 부팅 · 되살리기 포함)마다 기록 시작 시각을 새로 둔다.
                    LocationRecordPrefs.setRecordingSince(this, System.currentTimeMillis())
                    recordingMarked = true
                }
                return true
            } catch (e: Exception) {
                // Android 12+ 백그라운드 시작 제한 · 14+ 위치 권한 확인 실패.
                Log.w(TAG, "startForeground failed", e)
            }
        }
        // 켜짐인데 백그라운드 위치 권한이 실제로 없으면 기록 끝을 남긴다. 꺼짐이면 끌 때 이미 남겼고,
        // startForeground 예외(권한은 있음)는 기록이 끝난 게 아니다.
        if (LocationRecordPrefs.enabled(this) && !hasBackgroundPermission(this)) writeStopMarker(this)
        stopUpdates()
        stopWatchdog()
        stopTransitions()
        stopSelf()
        return false
    }

    /** prefs 의 모드 · 단계대로 위치 요청과 전환 구독을 맞춘다. */
    private fun apply() {
        val stillDetection = stillDetection()
        if (stillDetection) startTransitions() else stopTransitions()
        if (!stillDetection) LocationRecordPrefs.setPhase(this, Phase.MOVING)
        stopUpdates()
        if (LocationRecordPrefs.phase(this) == Phase.MOVING) {
            stopWatchdog()
            startUpdates()
        } else {
            startWatchdog()
        }
    }

    /** 정지 감지를 쓰려는지(평소 + 활동 인식 권한). 구독 성공 여부는 [transitionsOn]. */
    private fun stillDetection(): Boolean =
        mode == LocationRecordRules.MODE_NORMAL && hasActivityRecognition(this)

    private fun onTransition(enteredStill: Boolean) {
        val (next, action) = LocationRecordRules.onTransition(
            mode,
            LocationRecordPrefs.phase(this),
            enteredStill,
            stillDetection() && transitionsOn,
        )
        LocationRecordPrefs.setPhase(this, next)
        when (action) {
            Action.Pause -> {
                stopUpdates()
                LocationRecordPrefs.setStillSince(this, System.currentTimeMillis())
                stillAnchor = null
                fixOnce(still = true)
                startWatchdog()
            }
            Action.ResumeAndFix -> {
                stopWatchdog()
                startUpdates()
                fixOnce(still = false)
            }
            Action.None -> Unit
        }
    }

    /**
     * 이탈 전환 없이 정지를 끝낼지 본다(감시가 움직임을 봤거나 정지가 너무 길다). 한 점을 새로 잡아
     * 정지 점 100m 안이면 `still` 점으로 남기고 정지를 이어 간다 — 머문 곳이 그 점까지 이어진다. 멀면
     * `still = 0` 으로 남기고 움직이는 중으로 바꾼다. 점을 못 잡으면 정지를 그대로 둔다.
     */
    private fun resumeFromStill() {
        if (resumeCheckPending) return
        resumeCheckPending = true
        currentFix { location ->
            resumeCheckPending = false
            if (destroyed || LocationRecordPrefs.phase(this) != Phase.STILL) return@currentFix
            if (location == null) {
                Log.w(TAG, "no fix to confirm leaving still, staying still")
                startWatchdog()
                return@currentFix
            }
            val anchor = stillAnchor
            if (anchor == null ||
                LocationRecordRules.stillResumeIsStillThere(
                    anchor.distanceTo(location),
                    accuracyOf(location),
                    accuracyOf(anchor),
                )
            ) {
                // 정지 점을 못 잡았던 정지면 이 점을 정지 점으로 삼는다.
                if (anchor == null) stillAnchor = location
                Log.i(TAG, "still there, keeping still")
                LocationRecordPrefs.setStillSince(this, System.currentTimeMillis())
                saveAsync(location, still = true)
                startWatchdog()
            } else {
                Log.i(TAG, "left the still point, resuming")
                LocationRecordPrefs.setPhase(this, Phase.MOVING)
                stopWatchdog()
                startUpdates()
                saveAsync(location, still = false)
            }
        }
    }

    /** 메인 스레드(watchdogCallback 은 메인 루퍼). */
    private fun onWatchdogFix(location: Location) {
        if (destroyed || !watching || LocationRecordPrefs.phase(this) != Phase.STILL) return
        val anchor = stillAnchor
        if (anchor == null) {
            stillAnchor = location
            return
        }
        val resume = LocationRecordRules.watchdogShouldResume(
            anchor.distanceTo(location),
            accuracyOf(location),
            accuracyOf(anchor),
        )
        if (resume) {
            Log.i(TAG, "watchdog saw movement while still, checking")
            resumeFromStill()
        }
    }

    private fun accuracyOf(location: Location): Float? =
        if (location.hasAccuracy()) location.accuracy else null

    @SuppressLint("MissingPermission")
    private fun startWatchdog() {
        if (watching) return
        val rules = LocationRecordRules.watchdogRequest
        val request = LocationRequest.Builder(rules.priority, rules.intervalMs)
            .setMinUpdateDistanceMeters(rules.minDistanceM)
            .setMaxUpdateDelayMillis(rules.maxDelayMs)
            .build()
        try {
            watching = true
            fused.requestLocationUpdates(request, watchdogCallback, Looper.getMainLooper())
                .addOnFailureListener(mainExecutor) { e ->
                    // 감시가 없어도 이탈 전환 · 6시간 규칙이 남는다.
                    Log.w(TAG, "watchdog request failed", e)
                    if (destroyed || !watching) return@addOnFailureListener
                    fused.removeLocationUpdates(watchdogCallback)
                    watching = false
                    if (e is SecurityException) onPermissionLost(e)
                }
        } catch (e: SecurityException) {
            watching = false
            onPermissionLost(e)
        }
    }

    private fun stopWatchdog() {
        if (!watching) return
        fused.removeLocationUpdates(watchdogCallback)
        watching = false
    }

    @SuppressLint("MissingPermission")
    private fun startUpdates() {
        if (updating) return
        val rules = LocationRecordRules.requestFor(mode, intervalSec)
        val request = LocationRequest.Builder(rules.priority, rules.intervalMs)
            .setMinUpdateDistanceMeters(rules.minDistanceM)
            .setMaxUpdateDelayMillis(rules.maxDelayMs)
            .build()
        val gen = ++updatesGen
        try {
            updating = true
            fused.requestLocationUpdates(request, callback, worker.looper)
                .addOnFailureListener(mainExecutor) { e ->
                    Log.w(TAG, "location updates failed", e)
                    // 그 사이 멈췄거나 다시 걸었으면 옛 요청의 실패다. 지금 요청을 건드리지 않는다.
                    if (!LocationRecordRules.shouldRetryUpdates(gen, updatesGen, destroyed)) {
                        return@addOnFailureListener
                    }
                    fused.removeLocationUpdates(callback)
                    updating = false
                    if (e is SecurityException) {
                        onPermissionLost(e)
                    } else {
                        scheduleUpdatesRetry(gen)
                    }
                }
        } catch (e: SecurityException) {
            updating = false
            onPermissionLost(e)
        }
    }

    /** [gen] 요청이 실패했다. 그대로 최신이고 아직 움직이는 중이면 60초 뒤 다시 건다. */
    private fun scheduleUpdatesRetry(gen: Int) {
        mainHandler.postDelayed({
            if (!LocationRecordRules.shouldRetryUpdates(gen, updatesGen, destroyed)) return@postDelayed
            if (updating || LocationRecordPrefs.phase(this) != Phase.MOVING) return@postDelayed
            Log.i(TAG, "retrying location updates")
            startUpdates()
        }, LocationRecordRules.UPDATES_RETRY_MS)
    }

    private fun stopUpdates() {
        updatesGen++
        if (!updating) return
        fused.removeLocationUpdates(callback)
        updating = false
    }

    /** 지금 위치 한 점. 못 잡으면 5분 안의 마지막 위치로 대신하고, 그것도 없으면 건너뛴다. */
    private fun fixOnce(still: Boolean) {
        currentFix { location ->
            if (location == null) return@currentFix
            if (still) stillAnchor = location
            saveAsync(location, still)
        }
    }

    /**
     * 지금 위치를 잡아 [onFix] 에 넘긴다. 못 잡으면 5분 안의 마지막 위치, 그것도 없으면 null. 메인
     * 스레드에서 부른다. 서비스가 끝났으면 부르지 않는다.
     */
    @SuppressLint("MissingPermission")
    private fun currentFix(onFix: (Location?) -> Unit) {
        val priority = LocationRecordRules.requestFor(mode).priority
        try {
            fused.getCurrentLocation(priority, CancellationTokenSource().token)
                .addOnSuccessListener(mainExecutor) { location ->
                    if (destroyed) return@addOnSuccessListener
                    if (location != null) onFix(location) else lastKnown(onFix)
                }
                .addOnFailureListener(mainExecutor) { e ->
                    Log.w(TAG, "current location failed", e)
                    if (!destroyed) lastKnown(onFix)
                }
        } catch (e: SecurityException) {
            onPermissionLost(e)
        }
    }

    @SuppressLint("MissingPermission")
    private fun lastKnown(onFix: (Location?) -> Unit) {
        try {
            fused.lastLocation
                .addOnSuccessListener(mainExecutor) { location ->
                    if (destroyed) return@addOnSuccessListener
                    when {
                        location == null -> {
                            Log.w(TAG, "no fix: current and last location both empty")
                            onFix(null)
                        }
                        LocationRecordRules.isFreshFallback(location.time, System.currentTimeMillis()) ->
                            onFix(location)
                        else -> {
                            Log.w(TAG, "no fix: last location older than 5 minutes, skipped")
                            onFix(null)
                        }
                    }
                }
                .addOnFailureListener(mainExecutor) { e ->
                    Log.w(TAG, "no fix: current and last location both failed", e)
                    if (!destroyed) onFix(null)
                }
        } catch (e: SecurityException) {
            onPermissionLost(e)
        }
    }

    /** inbox 쓰기는 worker 스레드에서. */
    private fun saveAsync(location: Location, still: Boolean) {
        executor.execute { save(location, still) }
    }

    private fun save(location: Location, still: Boolean) {
        try {
            LocationInbox.get(this).insert(
                t = location.time,
                lat = location.latitude,
                lng = location.longitude,
                acc = if (location.hasAccuracy()) location.accuracy.toDouble() else null,
                mode = mode,
                still = still,
            )
            LocationRecordPrefs.setLastSaved(
                this,
                LocationRecordRules.SavedPoint(
                    timeMs = location.time,
                    lat = location.latitude,
                    lng = location.longitude,
                    accuracyM = if (location.hasAccuracy()) location.accuracy.toDouble() else null,
                ),
            )
        } catch (e: Exception) {
            Log.w(TAG, "inbox insert failed", e)
        }
    }

    @SuppressLint("MissingPermission")
    private fun startTransitions() {
        if (transitionsOn || transitionsPending) return
        val request = ActivityTransitionRequest(
            listOf(
                ActivityTransition.Builder()
                    .setActivityType(DetectedActivity.STILL)
                    .setActivityTransition(ActivityTransition.ACTIVITY_TRANSITION_ENTER)
                    .build(),
                ActivityTransition.Builder()
                    .setActivityType(DetectedActivity.STILL)
                    .setActivityTransition(ActivityTransition.ACTIVITY_TRANSITION_EXIT)
                    .build(),
            ),
        )
        val gen = ++transitionGen
        transitionsPending = true
        try {
            ActivityRecognition.getClient(this)
                .requestActivityTransitionUpdates(request, transitionIntent())
                .addOnSuccessListener(mainExecutor) {
                    if (destroyed || gen != transitionGen) return@addOnSuccessListener
                    transitionsPending = false
                    transitionsOn = true
                }
                .addOnFailureListener(mainExecutor) { e ->
                    Log.w(TAG, "transition updates failed", e)
                    if (destroyed || gen != transitionGen) return@addOnFailureListener
                    onTransitionsFailed()
                }
        } catch (e: SecurityException) {
            Log.w(TAG, "activity recognition denied", e)
            onTransitionsFailed()
        }
    }

    /** 정지 감지 없이 평소 간격으로 돈다 — 멈춰 있었다면 요청을 다시 건다. */
    private fun onTransitionsFailed() {
        transitionsPending = false
        transitionsOn = false
        LocationRecordPrefs.setPhase(this, Phase.MOVING)
        stopWatchdog()
        startUpdates()
    }

    /** 이전 서비스 인스턴스가 건 구독도 지우도록 늘 해제를 보낸다(같은 PendingIntent 라 멱등). */
    @SuppressLint("MissingPermission")
    private fun stopTransitions() {
        transitionGen++
        transitionsPending = false
        try {
            ActivityRecognition.getClient(this).removeActivityTransitionUpdates(transitionIntent())
        } catch (e: SecurityException) {
            Log.w(TAG, "activity recognition denied", e)
        }
        transitionsOn = false
    }

    /** Play Services 가 결과를 채워 넣어야 해서 mutable(Android 12+). 대상은 명시적 리시버. */
    private fun transitionIntent(): PendingIntent {
        val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        return PendingIntent.getBroadcast(
            this,
            TRANSITION_REQUEST_CODE,
            Intent(this, ActivityTransitionReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or mutable,
        )
    }

    /** 메인 스레드에서만 불린다(동기 호출 · mainExecutor 리스너). */
    private fun onPermissionLost(e: SecurityException) {
        Log.w(TAG, "location permission lost", e)
        if (!hasBackgroundPermission(this)) writeStopMarker(this)
        stopUpdates()
        stopWatchdog()
        stopTransitions()
        stopSelf()
    }

    /** 알림 권한(Android 13+)이 없으면 보이지 않을 뿐 서비스는 돈다. */
    private fun notification(): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                getString(R.string.location_record_channel_name),
                NotificationManager.IMPORTANCE_LOW,
            ),
        )
        val open = PendingIntent.getActivity(
            this,
            NOTIFICATION_ID,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val stop = PendingIntent.getService(
            this,
            NOTIFICATION_ID,
            Intent(this, LocationRecordService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val title = if (mode == LocationRecordRules.MODE_DENSE) {
            when (val label = LocationRecordRules.intervalLabel(intervalSec)) {
                is LocationRecordRules.IntervalLabel.Seconds ->
                    getString(R.string.location_record_notification_interval, label.seconds)
                is LocationRecordRules.IntervalLabel.Minutes ->
                    getString(R.string.location_record_notification_interval_minutes, label.minutes)
                is LocationRecordRules.IntervalLabel.MinutesSeconds -> getString(
                    R.string.location_record_notification_interval_minutes_seconds,
                    label.minutes,
                    label.seconds,
                )
            }
        } else {
            getString(R.string.location_record_notification_normal)
        }
        return Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_location)
            .setContentTitle(title)
            .setContentIntent(open)
            .setOngoing(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_SERVICE)
            .addAction(
                Notification.Action.Builder(
                    null,
                    getString(R.string.location_record_stop),
                    stop,
                ).build(),
            )
            .build()
    }
}
