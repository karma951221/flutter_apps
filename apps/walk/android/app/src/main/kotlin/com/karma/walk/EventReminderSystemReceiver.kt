package com.karma.walk

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * 재부팅 · 앱 업데이트 · 시계(`TIME_SET`) · 시간대가 바뀐 뒤 저장소에서 일정 알림을 다시 건다(Dart 없이).
 *
 * 시계를 손으로 바꿨으면 이어서 Dart `resync` 가 계획 전체를 새로 맞춘다 — 앞으로 갔다 되돌리면 그사이
 * 버린 기록은 저장소만으로 살릴 수 없다. 시간대는 `TimeZoneChangedReceiver` 가 같은 `resync` 를 부르므로
 * 여기서 또 부르지 않는다.
 */
class EventReminderSystemReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> EventReminderAlarms.restore(context)
            Intent.ACTION_TIME_CHANGED -> {
                EventReminderAlarms.restore(context)
                resync(context)
            }
        }
    }

    /** goAsync 한도(10초) 안에 끝나도록 [TIMEOUT_MS] 뒤에는 기다리지 않는다. onReceive 는 메인 스레드다. */
    private fun resync(context: Context) {
        val pending = goAsync()
        BackgroundDispatcher.dispatch(context, BackgroundJob.resync, TIMEOUT_MS) { _, reason ->
            Log.i(TAG, "time changed, resync: $reason")
            pending.finish()
        }
    }

    private companion object {
        const val TAG = "WalkEventReminders"
        const val TIMEOUT_MS = 9_000L
    }
}
