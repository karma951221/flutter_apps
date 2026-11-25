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
     * [rule] 이 정한 것을 한다([EventReminderRules.perform]). 한 번에 하나만 돈다 — 수신기와 두 엔진의
     * 채널이 겹쳐도 저장과 예약 · 알림의 순서가 어긋나지 않게 처음부터 끝까지 묶는다.
     *
     * 저장은 `commit`. 디스크에 쓰지 못해도 메모리에는 남아 이 프로세스에서는 울린다.
     */
    @Synchronized
    fun update(
        context: Context,
        device: EventReminderDevice,
        rule: (EventReminderBook) -> EventReminderPlan,
    ): Boolean = EventReminderRules.perform(
        plan = rule(read(context)),
        save = { book -> write(context, book) },
        device = device,
    )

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
        return editor.commit().also { if (!it) Log.e(TAG, "store commit failed") }
    }

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun encode(record: EventReminderRecord): String = JSONObject()
        .put("key", record.key)
        .put("notifId", record.notifId)
        .put("at", record.entry.at)
        .put("start", record.entry.start)
        .put("end", record.entry.end)
        .put("atWall", record.entry.atWall)
        .put("startWall", record.entry.startWall)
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
                atWall = o.getString("atWall"),
                startWall = o.getString("startWall"),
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
