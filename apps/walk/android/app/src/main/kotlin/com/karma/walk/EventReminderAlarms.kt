package com.karma.walk

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.util.Log

/**
 * 일정 알림을 AlarmManager 에 걸고 알림으로 띄운다. 알람 미리 알림과 알림 채널 · 알림 tag · 인텐트 액션 ·
 * 수신기가 모두 다르다 — 서로 지우지 않는다.
 *
 * 하나가 실패해도(권한 · 예약 한도) 나머지는 계속한다.
 */
internal object EventReminderAlarms {
    const val ACTION_FIRE = "com.karma.walk.EVENT_REMINDER_FIRE"
    const val ACTION_SNOOZE = "com.karma.walk.EVENT_REMINDER_SNOOZE"
    const val ACTION_CLOSE = "com.karma.walk.EVENT_REMINDER_CLOSE"
    const val ACTION_OPEN = "com.karma.walk.EVENT_REMINDER_OPEN"
    const val EXTRA_KEY = "event_key"
    const val EXTRA_NOTIF_ID = "notif_id"
    const val EXTRA_FIRE_AT = "fire_at"

    private const val TAG = "WalkEventReminders"
    private const val CHANNEL_ID = "walk_schedule"
    private const val NOTIFICATION_TAG = "schedule"

    /**
     * `replaceAll`. 틀린 항목이 있거나 저장하고 · 걸고 · 띄우는 데 하나라도 실패하면 나머지를 마치고 false
     * (Dart 가 "알림을 걸지 못했어요" 를 띄운다).
     */
    fun replaceAll(context: Context, future: EventReminderList, due: EventReminderList): Boolean {
        val done = run(context) { book, now ->
            EventReminderRules.reconcile(
                book,
                future.entries,
                due.entries,
                now,
                brokenKeys = future.brokenKeys + due.brokenKeys,
                keepUnmatched = future.hasUnreadable || due.hasUnreadable,
            )
        }
        return done && !future.isBroken && !due.isBroken
    }

    /** 재부팅 · 업데이트 · 시계 · 시간대 변경: 저장소에서 다시 건다. */
    fun restore(context: Context): Boolean = run(context, EventReminderRules::onBoot)

    fun fire(context: Context, key: String, notifId: Int, fireAt: Long) {
        run(context) { book, now -> EventReminderRules.onFire(book, key, notifId, fireAt, now) }
    }

    fun snooze(context: Context, key: String, notifId: Int) {
        run(context) { book, now -> EventReminderRules.onSnooze(book, key, notifId, now) }
        // 기록이 없거나 이미 스누즈한 알림이어도 누른 알림은 닫는다.
        dismiss(context, notifId)
    }

    /** [닫기] 는 알림만 닫는다. 기록은 띄운 것으로 남는다([EventReminderState.SHOWN]). */
    fun dismiss(context: Context, notifId: Int) {
        cancelNotification(context, notifId)
    }

    private fun cancelNotification(context: Context, notifId: Int): Boolean =
        guarded("dismiss") { notifications(context).cancel(NOTIFICATION_TAG, notifId) }

    /** 시각은 앞 일이 끝난 뒤(잠금 안)에 읽는다. */
    private fun run(
        context: Context,
        rule: (EventReminderBook, Long) -> EventReminderPlan,
    ): Boolean = EventReminderStore.update(context, Device(context)) { book ->
        rule(book, System.currentTimeMillis())
    }

    private class Device(private val context: Context) : EventReminderDevice {
        override fun disarm(record: EventReminderRecord) =
            guarded("cancel") { disarm(context, record.notifId) }

        override fun dismiss(record: EventReminderRecord) =
            cancelNotification(context, record.notifId)

        override fun arm(record: EventReminderRecord) = guarded("arm") { arm(context, record) }

        override fun update(record: EventReminderRecord) = guarded("update") {
            if (isVisible(context, record.notifId)) show(context, record, silent = true)
        }

        override fun show(record: EventReminderRecord) =
            guarded("show") { show(context, record, silent = false) }
    }

    private fun arm(context: Context, record: EventReminderRecord) {
        val fireAt = record.fireAt ?: return
        val manager = context.getSystemService(AlarmManager::class.java)
        val intent = fireIntent(context, record.notifId, record.key, fireAt)
        val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager.canScheduleExactAlarms()
        try {
            if (exact) {
                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fireAt, intent)
            } else {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fireAt, intent)
            }
        } catch (e: SecurityException) {
            Log.w(TAG, "exact alarm denied, falling back to inexact", e)
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fireAt, intent)
        }
    }

    /** extra 는 PendingIntent 의 같고 다름에 들지 않는다 — 요청 코드(알림 id)로 찾는다. */
    private fun disarm(context: Context, notifId: Int) {
        val intent = fireIntent(context, notifId, "", 0)
        context.getSystemService(AlarmManager::class.java).cancel(intent)
        intent.cancel()
    }

    private fun isVisible(context: Context, notifId: Int): Boolean =
        notifications(context).activeNotifications.any {
            it.tag == NOTIFICATION_TAG && it.id == notifId
        }

    /** 알림을 띄운다. 알림 권한이 없으면 시스템이 조용히 무시한다. [silent] 면 떠 있는 것을 글만 고친다. */
    private fun show(context: Context, record: EventReminderRecord, silent: Boolean) {
        val entry = record.entry
        val timeout = EventReminderRules.timeoutAfter(entry, System.currentTimeMillis())
        val manager = notifications(context)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                context.getString(R.string.event_reminder_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            ),
        )
        // "민감한 내용 숨기기" 를 켠 잠금 화면에는 제목 · 장소 대신 이것이 보인다.
        val public = Notification.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_alarm)
            .setContentTitle(context.getString(R.string.event_reminder_public_title))
            .build()
        val builder = Notification.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_alarm)
            .setContentTitle(entry.title)
            .setContentText(entry.body)
            .setStyle(Notification.BigTextStyle().bigText(entry.body))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setPublicVersion(public)
            .setContentIntent(openIntent(context, record))
            .setAutoCancel(true)
            .setOnlyAlertOnce(silent)
        if (timeout != null) {
            builder.setTimeoutAfter(timeout)
            builder.addAction(
                button(context, record, ACTION_SNOOZE, R.string.event_reminder_snooze),
            )
        }
        builder.addAction(button(context, record, ACTION_CLOSE, R.string.event_reminder_close))
        manager.notify(NOTIFICATION_TAG, record.notifId, builder.build())
    }

    private fun button(
        context: Context,
        record: EventReminderRecord,
        action: String,
        label: Int,
    ): Notification.Action = Notification.Action.Builder(
        Icon.createWithResource(context, R.drawable.ic_stat_alarm),
        context.getString(label),
        broadcast(
            context,
            record.notifId,
            Intent(context, EventReminderReceiver::class.java)
                .setAction(action)
                .putExtra(EXTRA_KEY, record.key)
                .putExtra(EXTRA_NOTIF_ID, record.notifId),
        ),
    ).build()

    private fun openIntent(context: Context, record: EventReminderRecord): PendingIntent =
        PendingIntent.getActivity(
            context,
            record.notifId,
            Intent(context, MainActivity::class.java)
                .setAction(ACTION_OPEN)
                .putExtra(EXTRA_KEY, record.key)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    private fun fireIntent(
        context: Context,
        notifId: Int,
        key: String,
        fireAt: Long,
    ): PendingIntent = broadcast(
        context,
        notifId,
        Intent(context, EventReminderReceiver::class.java)
            .setAction(ACTION_FIRE)
            .putExtra(EXTRA_KEY, key)
            .putExtra(EXTRA_NOTIF_ID, notifId)
            .putExtra(EXTRA_FIRE_AT, fireAt),
    )

    /** 요청 코드가 같아도 액션이 달라 서로 다른 PendingIntent 다. */
    private fun broadcast(context: Context, notifId: Int, intent: Intent): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            notifId,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    private fun notifications(context: Context) =
        context.getSystemService(NotificationManager::class.java)

    private fun guarded(what: String, block: () -> Unit): Boolean = try {
        block()
        true
    } catch (e: Exception) {
        Log.e(TAG, "$what failed", e)
        false
    }
}
