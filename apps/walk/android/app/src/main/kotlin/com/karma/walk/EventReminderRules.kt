package com.karma.walk

import java.time.LocalDate
import java.time.format.DateTimeParseException

/**
 * Dart 가 준 일정 알림 하나(`walk/event_reminders` 의 `replaceAll`). 걸고 닫는 시각은 epoch millis,
 * "같은 시각인가" 는 벽시계 글([atWall] · [startWall], `yyyy-MM-ddTHH:mm`)로 견준다 — 시간대가 바뀌면
 * 같은 일정의 epoch 이 바뀐다(일정 설계 §6.2).
 */
internal data class EventReminderEntry(
    /** `일정 id|회차 날짜|몇 분 전` ([EventReminderRules.parseKey]). */
    val key: String,
    val at: Long,
    val start: Long,
    /** 알림이 저절로 닫히는 시각. 이때부터는 띄우지 않는다. */
    val end: Long,
    val atWall: String,
    val startWall: String,
    val title: String,
    val body: String,
)

internal enum class EventReminderState {
    /** 걸었고 아직 안 띄웠다. */
    ARMED,

    /** 띄웠다. 알림을 닫아도(닫기 · 밀기 · 재부팅) 남는다 — 빠지면 같은 알림이 또 뜬다. */
    SHOWN,

    /** [10분 뒤 다시] 를 눌러 [EventReminderRecord.snoozeAt] 을 기다린다. */
    SNOOZED,
}

/**
 * 저장 기록. [notifId] 는 저장소가 늘려 가며 주고 기록이 있는 동안 그대로다 — 알림 id 이자
 * PendingIntent 요청 코드. [snoozeAt] 은 [EventReminderState.SNOOZED] 일 때만 있다.
 */
internal data class EventReminderRecord(
    val entry: EventReminderEntry,
    val notifId: Int,
    val state: EventReminderState,
    val snoozeAt: Long? = null,
) {
    val key: String get() = entry.key

    /** AlarmManager 가 깨울 시각. 띄운 것은 기다리는 것이 없다. */
    val fireAt: Long?
        get() = when (state) {
            EventReminderState.ARMED -> entry.at
            EventReminderState.SNOOZED -> snoozeAt
            EventReminderState.SHOWN -> null
        }

    fun armed(entry: EventReminderEntry): EventReminderRecord =
        copy(entry = entry, state = EventReminderState.ARMED, snoozeAt = null)

    fun shown(entry: EventReminderEntry = this.entry): EventReminderRecord =
        copy(entry = entry, state = EventReminderState.SHOWN, snoozeAt = null)

    fun snoozed(entry: EventReminderEntry, until: Long): EventReminderRecord =
        copy(entry = entry, state = EventReminderState.SNOOZED, snoozeAt = until)
}

/** 일정 알림 기록 모음(순수, 바뀌지 않는다). [EventReminderStore] 가 SharedPreferences 와 오간다. */
internal data class EventReminderBook(
    private val records: Map<String, EventReminderRecord>,
    /** 다음에 줄 [EventReminderRecord.notifId]. 기록을 지워도 줄지 않아 다시 쓰이지 않는다. */
    val nextId: Int,
) {
    fun all(): List<EventReminderRecord> = records.values.toList()

    fun get(key: String): EventReminderRecord? = records[key]

    fun with(changed: List<EventReminderRecord>): EventReminderBook =
        copy(records = records + changed.associateBy { it.key })

    companion object {
        /** [storedNextId] 가 없거나 낡았으면(저장값이 깨짐) 쓰는 중인 id 뒤부터 준다. */
        fun of(records: Collection<EventReminderRecord>, storedNextId: Int?): EventReminderBook {
            val afterUsed = following(records.maxOfOrNull { it.notifId } ?: 0)
            return EventReminderBook(
                records.associateBy { it.key },
                maxOf(1, storedNextId ?: 1, afterUsed),
            )
        }

        fun following(id: Int): Int = if (id == Int.MAX_VALUE) 1 else id + 1
    }
}

/**
 * 규칙이 정한 것. [EventReminderRules.perform] 이 한다. [book] 은 띄우기 앞의 기록 — [showNow] 는 아직
 * `armed`/`snoozed` 이고, 실제로 띄운 것만 [bookAfterShowing] 으로 `shown` 이 된다.
 * - [cancel]: AlarmManager 예약을 지운다 · [dismiss]: 떠 있는 알림을 걷는다
 * - [arm]: [EventReminderRecord.fireAt] 에 건다(이미 걸린 것은 덮는다)
 * - [update]: 아직 떠 있을 때만 소리 없이 고친다 · [showNow]: 띄운다
 */
internal data class EventReminderPlan(
    val book: EventReminderBook,
    val arm: List<EventReminderRecord> = emptyList(),
    val cancel: List<EventReminderRecord> = emptyList(),
    val showNow: List<EventReminderRecord> = emptyList(),
    val update: List<EventReminderRecord> = emptyList(),
    val dismiss: List<EventReminderRecord> = emptyList(),
) {
    fun bookAfterShowing(shown: List<EventReminderRecord>): EventReminderBook =
        book.with(shown.map { it.shown() })
}

/** 규칙이 시키는 기기 일. 실패하면 false(던지지 않는다). */
internal interface EventReminderDevice {
    fun disarm(record: EventReminderRecord): Boolean

    fun dismiss(record: EventReminderRecord): Boolean

    fun arm(record: EventReminderRecord): Boolean

    /** 아직 떠 있을 때만 소리 없이 고친다. */
    fun update(record: EventReminderRecord): Boolean

    fun show(record: EventReminderRecord): Boolean
}

/**
 * 채널로 온 목록 하나. [brokenKeys] 는 틀렸지만 열쇠는 읽은 항목, [hasUnreadable] 은 열쇠도 못 읽은 항목이
 * 있었다는 뜻.
 */
internal data class EventReminderList(
    val entries: List<EventReminderEntry>,
    val brokenKeys: Set<String>,
    val hasUnreadable: Boolean,
) {
    val isBroken: Boolean get() = brokenKeys.isNotEmpty() || hasUnreadable
}

/** 알림을 눌러 열 회차. [day] 는 `yyyy-MM-dd`(원래 회차 날짜). */
internal data class EventReminderKey(val eventId: String, val day: String)

/** 일정 알림을 언제 걸고 · 띄우고 · 걷을지(순수). 일정 설계 §7. */
internal object EventReminderRules {
    const val SNOOZE_MS = 10 * 60_000L

    private const val MAX_KEY_LENGTH = 256
    private val DAY = Regex("[0-9]{4}-[0-9]{2}-[0-9]{2}")
    private val WALL = Regex("[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}")
    private val MINUTES = Regex("[0-9]{1,7}")

    /**
     * `replaceAll` — 저장한 기록과 새 계획을 견준다(§7 표). 몇 번 해도 같다: 다시 걸 뿐 다시 띄우지 않는다.
     *
     * 표에 없는 경우 둘. (1) 끝난 일정은 어느 목록에 있어도 버린다. (2) 이미 띄운 것이 시각 그대로
     * `future` 로 오면(계획이 오는 사이에 울렸다 · 시계를 뒤로 돌렸다) 다시 띄우지 않는다([alreadyHandled]).
     *
     * 틀린 항목 때문에 걸어 둔 것을 잃지 않는다: [brokenKeys] 의 기록은 그대로 두고, 열쇠도 못 읽은 항목이
     * 있으면([keepUnmatched]) 어느 목록에도 없는 기록을 걷지 않는다.
     */
    fun reconcile(
        book: EventReminderBook,
        future: List<EventReminderEntry>,
        due: List<EventReminderEntry>,
        now: Long,
        brokenKeys: Set<String> = emptySet(),
        keepUnmatched: Boolean = false,
    ): EventReminderPlan {
        val futureByKey = future.filter { it.end > now }.associateBy { it.key }
        val dueByKey = due.filter { it.end > now }.associateBy { it.key }
        val changes = Changes(book)
        for (record in book.all()) {
            val next = futureByKey[record.key]
            val late = dueByKey[record.key]
            when {
                next != null && !alreadyHandled(record, next, now) -> changes.rearm(record, next)
                next != null -> changes.keepOrDrop(record, next, now)
                record.key in brokenKeys -> Unit
                late != null -> changes.keepOrDrop(record, late, now)
                keepUnmatched -> Unit
                else -> changes.drop(record)
            }
        }
        for (entry in futureByKey.values) {
            if (book.get(entry.key) == null) changes.add(entry)
        }
        return changes.toPlan()
    }

    /**
     * 재부팅 · 앱 업데이트 · 시계 · 시간대 변경 뒤. 남은 것을 다시 걸고, 놓친 것은 일정이 아직 안 끝났으면
     * 바로 띄우고, 끝난 것은 버린다. 이미 띄운 것은 끝날 때까지 그대로 둔다(시계를 뒤로 돌려도).
     */
    fun onBoot(book: EventReminderBook, now: Long): EventReminderPlan {
        val changes = Changes(book)
        for (record in book.all()) {
            val fireAt = record.fireAt
            when {
                record.entry.end <= now -> changes.drop(record)
                fireAt == null -> Unit
                fireAt <= now -> changes.show(record)
                // 시계를 뒤로 돌렸으면 스누즈가 10분보다 멀어진다.
                record.state == EventReminderState.SNOOZED ->
                    changes.arm(record.snoozed(record.entry, minOf(fireAt, now + SNOOZE_MS)))
                else -> changes.arm(record)
            }
        }
        return changes.toPlan()
    }

    /**
     * AlarmManager 가 깨웠다. [fireAt] 은 걸 때의 시각 — 기록이 없거나 그 사이 바뀌었으면 아무것도 안 한다.
     * 깨운 뒤 시계가 뒤로 갔으면 다시 건다.
     */
    fun onFire(
        book: EventReminderBook,
        key: String,
        notifId: Int,
        fireAt: Long,
        now: Long,
    ): EventReminderPlan {
        val record = book.get(key)
        if (record == null || record.notifId != notifId || record.fireAt != fireAt) {
            return EventReminderPlan(book)
        }
        val changes = Changes(book)
        when {
            record.entry.end <= now -> changes.drop(record)
            fireAt > now -> changes.arm(record)
            else -> changes.show(record)
        }
        return changes.toPlan()
    }

    /** [10분 뒤 다시]. 일정이 끝나는 시각을 넘지 않는다. 이미 끝났으면 버린다. */
    fun onSnooze(
        book: EventReminderBook,
        key: String,
        notifId: Int,
        now: Long,
    ): EventReminderPlan {
        val record = book.get(key)
        if (record == null || record.notifId != notifId) return EventReminderPlan(book)
        // 시각이 지났는데 `shown` 이 아니면 띄우고 저장하기 전에 죽은 것이다([perform]). 앞으로 걸린 것은
        // 이미 스누즈했거나 새로 건 것이라 그대로 둔다.
        val fireAt = record.fireAt
        if (fireAt != null && fireAt > now) return EventReminderPlan(book)
        val changes = Changes(book)
        if (record.entry.end <= now) {
            changes.drop(record)
        } else {
            changes.dismiss(record)
            changes.arm(record.snoozed(record.entry, minOf(now + SNOOZE_MS, record.entry.end)))
        }
        return changes.toPlan()
    }

    /**
     * [plan] 을 한다. 걸기는 저장이 먼저 — 걸다 죽어도 기록이 남아 다음 재부팅 · `replaceAll` 이 건다.
     * 띄우기는 알림이 먼저 — 띄우다 죽거나 실패하면 `armed`/`snoozed` 로 남아 다시 띄운다(같은 id 라 바꿔
     * 붙을 뿐이다). 반대 순서면 조용히 빠진다.
     *
     * 하나가 실패해도 끝까지 한다. 저장 · 걸기 · 띄우기가 하나라도 실패하면 false.
     */
    fun perform(
        plan: EventReminderPlan,
        save: (EventReminderBook) -> Boolean,
        device: EventReminderDevice,
    ): Boolean {
        var ok = save(plan.book)
        plan.cancel.forEach { device.disarm(it) }
        plan.dismiss.forEach { device.dismiss(it) }
        for (record in plan.arm) if (!device.arm(record)) ok = false
        plan.update.forEach { device.update(it) }
        val shown = plan.showNow.filter { device.show(it) }
        if (shown.size < plan.showNow.size) ok = false
        if (shown.isNotEmpty() && !save(plan.bookAfterShowing(shown))) ok = false
        return ok
    }

    /** 알림이 저절로 닫힐 때까지(`setTimeoutAfter`). 이미 끝났으면 null. */
    fun timeoutAfter(entry: EventReminderEntry, now: Long): Long? =
        (entry.end - now).takeIf { it > 0 }

    /**
     * `일정 id|yyyy-MM-dd|몇 분 전`. 오른쪽부터 나눠 일정 id 에 `|` 가 있어도 된다. 형식이 틀리면 null —
     * 알림을 눌러 온 값은 다른 앱도 보낼 수 있다.
     */
    fun parseKey(key: String?): EventReminderKey? {
        if (key == null || key.length > MAX_KEY_LENGTH) return null
        val minutesBar = key.lastIndexOf('|')
        if (minutesBar <= 0) return null
        val dayBar = key.lastIndexOf('|', minutesBar - 1)
        if (dayBar <= 0) return null
        val day = key.substring(dayBar + 1, minutesBar)
        if (!MINUTES.matches(key.substring(minutesBar + 1)) || !DAY.matches(day)) return null
        try {
            LocalDate.parse(day)
        } catch (e: DateTimeParseException) {
            return null
        }
        return EventReminderKey(key.substring(0, dayBar), day)
    }

    /** 채널로 온 목록. 목록이 아니면 null, 항목이 틀렸으면 그 항목만 빼고 적어 둔다. */
    fun entriesOf(raw: Any?): EventReminderList? {
        val list = raw as? List<*> ?: return null
        val entries = mutableListOf<EventReminderEntry>()
        val brokenKeys = mutableSetOf<String>()
        var hasUnreadable = false
        for (item in list) {
            val map = item as? Map<*, *>
            val key = (map?.get("key") as? String)?.takeIf { parseKey(it) != null }
            if (map == null || key == null) {
                hasUnreadable = true
                continue
            }
            val entry = entryOf(key, map)
            if (entry == null) brokenKeys += key else entries += entry
        }
        return EventReminderList(entries, brokenKeys, hasUnreadable)
    }

    private fun entryOf(key: String, map: Map<*, *>): EventReminderEntry? {
        fun wall(name: String) = (map[name] as? String)?.takeIf { WALL.matches(it) }
        return EventReminderEntry(
            key = key,
            at = (map["at"] as? Number)?.toLong() ?: return null,
            start = (map["start"] as? Number)?.toLong() ?: return null,
            end = (map["end"] as? Number)?.toLong() ?: return null,
            atWall = wall("atWall") ?: return null,
            startWall = wall("startWall") ?: return null,
            title = map["title"] as? String ?: return null,
            body = map["body"] as? String ?: return null,
        )
    }

    /**
     * 같은 순간의 같은 알림을 이미 띄웠다 — 여기는 epoch 도 같아야 한다. 벽시계만 같으면(서쪽으로 이동해
     * 같은 현지 시각이 다시 앞에 옴) 표대로 새로 건다. 스누즈는 알림 시각이 지났을 때만 — 시각이 앞으로 남았으면
     * (시계를 뒤로 돌림) 표대로 스누즈를 버리고 새로 건다.
     */
    private fun alreadyHandled(
        record: EventReminderRecord,
        entry: EventReminderEntry,
        now: Long,
    ): Boolean {
        val before = record.entry
        if (before.at != entry.at || before.start != entry.start) return false
        if (before.atWall != entry.atWall || before.startWall != entry.startWall) return false
        return when (record.state) {
            EventReminderState.ARMED -> false
            EventReminderState.SHOWN -> true
            EventReminderState.SNOOZED -> entry.at <= now
        }
    }

    /** 바꿀 것을 모은다. 기록이 사라지면 어느 상태였든 예약과 알림을 함께 걷는다. */
    private class Changes(book: EventReminderBook) {
        private val records = book.all().associateByTo(LinkedHashMap()) { it.key }
        private val usedIds = records.values.mapTo(HashSet()) { it.notifId }
        private var nextId = book.nextId
        private val arm = mutableListOf<EventReminderRecord>()
        private val cancel = mutableListOf<EventReminderRecord>()
        private val showNow = mutableListOf<EventReminderRecord>()
        private val update = mutableListOf<EventReminderRecord>()
        private val dismiss = mutableListOf<EventReminderRecord>()

        /** `future` 에 있다: 떠 있으면 걷고 · 스누즈를 버리고 새로 건다. */
        fun rearm(record: EventReminderRecord, entry: EventReminderEntry) {
            if (record.state != EventReminderState.ARMED) dismiss(record)
            arm(record.armed(entry))
        }

        /**
         * `due` 에 있다(알림 시각은 지났고 일정은 안 끝났다). 같은 시각인지는 벽시계로 본다 — 시간대만
         * 바뀌었으면 남기고 epoch 을 새것으로 고친다. 시각을 바꾼 것은 걷는다(저장하자마자 울리지 않게).
         */
        fun keepOrDrop(record: EventReminderRecord, entry: EventReminderEntry, now: Long) {
            val sameStart = record.entry.startWall == entry.startWall
            when (record.state) {
                EventReminderState.ARMED ->
                    if (record.entry.atWall == entry.atWall) show(record.armed(entry)) else drop(record)
                EventReminderState.SHOWN -> when {
                    !sameStart -> drop(record)
                    else -> {
                        val next = record.shown(entry)
                        put(next)
                        if (visiblyChanged(record.entry, entry)) update += next
                    }
                }
                EventReminderState.SNOOZED -> {
                    val until = record.snoozeAt ?: now
                    if (sameStart) arm(record.snoozed(entry, minOf(until, entry.end))) else drop(record)
                }
            }
        }

        fun add(entry: EventReminderEntry) {
            while (nextId in usedIds) nextId = EventReminderBook.following(nextId)
            val id = nextId
            usedIds += id
            nextId = EventReminderBook.following(id)
            arm(EventReminderRecord(entry, id, EventReminderState.ARMED))
        }

        fun arm(record: EventReminderRecord) {
            put(record)
            arm += record
        }

        fun show(record: EventReminderRecord) {
            put(record)
            showNow += record
        }

        fun dismiss(record: EventReminderRecord) {
            dismiss += record
        }

        fun drop(record: EventReminderRecord) {
            records.remove(record.key)
            cancel += record
            dismiss += record
        }

        fun toPlan() = EventReminderPlan(
            book = EventReminderBook(records, nextId),
            arm = arm,
            cancel = cancel,
            showNow = showNow,
            update = update,
            dismiss = dismiss,
        )

        private fun put(record: EventReminderRecord) {
            records[record.key] = record
        }

        /** 글이나 저절로 닫히는 시각이 바뀌었다. */
        private fun visiblyChanged(before: EventReminderEntry, after: EventReminderEntry) =
            before.title != after.title || before.body != after.body || before.end != after.end
    }
}
