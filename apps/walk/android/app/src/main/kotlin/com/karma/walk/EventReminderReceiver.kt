package com.karma.walk

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** 일정 알림: 알림 시각에 AlarmManager 가 깨운다 · [10분 뒤 다시] · [닫기]. 규칙은 [EventReminderRules]. */
class EventReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val key = intent.getStringExtra(EventReminderAlarms.EXTRA_KEY) ?: return
        val notifId = intent.getIntExtra(EventReminderAlarms.EXTRA_NOTIF_ID, -1)
        if (notifId < 0) return
        when (intent.action) {
            EventReminderAlarms.ACTION_FIRE -> EventReminderAlarms.fire(
                context,
                key,
                notifId,
                intent.getLongExtra(EventReminderAlarms.EXTRA_FIRE_AT, -1),
            )
            EventReminderAlarms.ACTION_SNOOZE -> EventReminderAlarms.snooze(context, key, notifId)
            EventReminderAlarms.ACTION_CLOSE -> EventReminderAlarms.dismiss(context, notifId)
        }
    }
}
