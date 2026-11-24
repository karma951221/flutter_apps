package com.karma.walk

import android.content.Context
import android.util.Log
import org.json.JSONObject

/**
 * 일정 알림 저장소. 알람 미리 알림과 따로인 SharedPreferences 에 기록 하나를 한 칸(`r:` + 열쇠 → JSON)에
 * 두고, 다음 알림 id 를 따로 둔다. 규칙은 [EventReminderRules] 에 있다.
 */
internal object EventReminderStore {
    const val PREFS = "walk_event_reminders"

    private const val TAG = "WalkEventReminders"
    private const val RECORD_PREFIX = "r:"
    private const val NEXT_ID = "next_id"

    /**
     * 읽고 → [rule] → 저장하고 → [apply]. 한 번에 하나만 돈다 — 수신기와 두 엔진의 채널이 겹쳐도 저장과
     * 예약의 순서가 어긋나지 않게 [apply] 까지 묶는다. 저장이 먼저(`commit`)라 걸거나 띄우다 프로세스가
     * 죽어도 기록이 남고, 다음 재부팅 · `replaceAll` 이 다시 건다.
     *
     * 디스크에 쓰지 못하면 false. 그래도 [apply] 는 한다 — 메모리에는 남아 이 프로세스에서는 울린다.
     */
    @Synchronized
    fun update(
        context: Context,
        rule: (EventReminderBook) -> EventReminderPlan,
        apply: (EventReminderPlan) -> Unit,
    ): Boolean {
        val plan = rule(read(context))
        val saved = write(context, plan.book)
        if (!saved) Log.e(TAG, "store commit failed")
        apply(plan)
        return saved
    }

    @Synchronized
    fun read(context: Context): EventReminderBook {
        val values = prefs(context).all
        val records = values.mapNotNull { (name, value) ->
            if (!name.startsWith(RECORD_PREFIX)) return@mapNotNull null
            decode(value as? String)?.takeIf { RECORD_PREFIX + it.key == name }
                ?: null.also { Log.w(TAG, "dropped a broken record") }
        }
        return EventReminderBook.of(records, values[NEXT_ID] as? Int)
    }

    private fun write(context: Context, book: EventReminderBook): Boolean {
        val editor = prefs(context).edit().clear()
        editor.putInt(NEXT_ID, book.nextId)
        for (record in book.all()) editor.putString(RECORD_PREFIX + record.key, encode(record))
        return editor.commit()
    }

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun encode(record: EventReminderRecord): String = JSONObject()
        .put("key", record.key)
        .put("notifId", record.notifId)
        .put("at", record.entry.at)
        .put("start", record.entry.start)
        .put("end", record.entry.end)
        .put("title", record.entry.title)
        .put("body", record.entry.body)
        .put("state", stateName(record.state))
        .apply { record.snoozeAt?.let { put("snoozeAt", it) } }
        .toString()

    private fun decode(json: String?): EventReminderRecord? = try {
        val o = JSONObject(json ?: "")
        val state = EventReminderState.values().first { stateName(it) == o.getString("state") }
        EventReminderRecord(
            entry = EventReminderEntry(
                key = o.getString("key"),
                at = o.getLong("at"),
                start = o.getLong("start"),
                end = o.getLong("end"),
                title = o.getString("title"),
                body = o.getString("body"),
            ),
            notifId = o.getInt("notifId"),
            state = state,
            snoozeAt = if (state == EventReminderState.SNOOZED) o.getLong("snoozeAt") else null,
        )
    } catch (e: Exception) {
        null
    }

    /** 저장 · 채널 `scheduled` 에 쓰는 이름(`armed` · `shown` · `snoozed`). */
    fun stateName(state: EventReminderState): String = when (state) {
        EventReminderState.ARMED -> "armed"
        EventReminderState.SHOWN -> "shown"
        EventReminderState.SNOOZED -> "snoozed"
    }
}
