package com.karma.walk

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * 재부팅 · 앱 업데이트 · 시계(`TIME_SET`) · 시간대가 바뀐 뒤 저장소에서 일정 알림을 다시 건다(Dart 없이).
 * 시간대가 바뀌면 이어서 `TimeZoneChangedReceiver` 의 `resync` 가 새 시각으로 `replaceAll` 한다.
 */
class EventReminderSystemReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> EventReminderAlarms.restore(context)
        }
    }
}
