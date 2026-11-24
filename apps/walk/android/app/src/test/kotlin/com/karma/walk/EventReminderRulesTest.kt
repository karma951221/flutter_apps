package com.karma.walk

import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class EventReminderRulesTest {
    private val minute = 60_000L
    private val now = 1_000_000_000L
    private val key = "event-1|2026-11-24|10"

    private fun entry(
        key: String = this.key,
        at: Long = now + 10 * minute,
        start: Long = at + 10 * minute,
        end: Long = start + 60 * minute,
        title: String = "저녁 약속",
        body: String = "오늘 19:00–20:00 · 강남역",
    ) = EventReminderEntry(key, at, start, end, title, body)

    private fun record(
        entry: EventReminderEntry,
        state: EventReminderState,
        notifId: Int = 7,
        snoozeAt: Long? = null,
    ) = EventReminderRecord(entry, notifId, state, snoozeAt)

    private fun armed(entry: EventReminderEntry, notifId: Int = 7) =
        record(entry, EventReminderState.ARMED, notifId)

    private fun shown(entry: EventReminderEntry, notifId: Int = 7) =
        record(entry, EventReminderState.SHOWN, notifId)

    private fun snoozed(entry: EventReminderEntry, snoozeAt: Long, notifId: Int = 7) =
        record(entry, EventReminderState.SNOOZED, notifId, snoozeAt)

    private fun book(vararg records: EventReminderRecord) =
        EventReminderBook.of(records.toList(), storedNextId = 8)

    private fun reconcile(
        book: EventReminderBook,
        future: List<EventReminderEntry> = emptyList(),
        due: List<EventReminderEntry> = emptyList(),
        at: Long = now,
    ) = EventReminderRules.reconcile(book, future, due, at)

    private fun ids(records: List<EventReminderRecord>) = records.map { it.notifId }

    /** 이 계획이 사용자에게 아무것도 하지 않는다(예약 다시 걸기는 괜찮다). */
    private fun assertQuiet(plan: EventReminderPlan) {
        assertTrue(plan.showNow.isEmpty())
        assertTrue(plan.update.isEmpty())
        assertTrue(plan.dismiss.isEmpty())
        assertTrue(plan.cancel.isEmpty())
    }

    // ── 스펙 §7 표(12칸) ──

    @Test
    fun `missing and future arms with a fresh id`() {
        val e = entry()

        val plan = reconcile(book(), future = listOf(e))

        val saved = plan.book.get(key)!!
        assertEquals(EventReminderState.ARMED, saved.state)
        assertEquals(e, saved.entry)
        assertEquals(listOf(saved), plan.arm)
        assertEquals(e.at, saved.fireAt)
        assertQuiet(plan)
    }

    @Test
    fun `missing and due is ignored (due without record is ignored)`() {
        val plan = reconcile(book(), due = listOf(entry(at = now - minute)))

        assertNull(plan.book.get(key))
        assertTrue(plan.arm.isEmpty())
        assertQuiet(plan)
    }

    @Test
    fun `armed and future arms again with the new values and the same id`() {
        val moved = entry(at = now + 30 * minute, title = "바뀐 제목")

        val plan = reconcile(book(armed(entry())), future = listOf(moved))

        assertEquals(armed(moved), plan.book.get(key))
        assertEquals(listOf(armed(moved)), plan.arm)
        assertQuiet(plan)
    }

    @Test
    fun `armed and due at the same time shows now (missed)`() {
        val e = entry(at = now - minute)
        val renamed = e.copy(title = "새 제목")

        val plan = reconcile(book(armed(e)), due = listOf(renamed))

        assertEquals(listOf(shown(renamed)), plan.showNow)
        assertEquals(shown(renamed), plan.book.get(key))
        assertTrue(plan.arm.isEmpty())
    }

    @Test
    fun `armed and due at a different time is dropped`() {
        val plan = reconcile(
            book(armed(entry(at = now + 10 * minute))),
            due = listOf(entry(at = now - minute)),
        )

        assertNull(plan.book.get(key))
        assertTrue(plan.showNow.isEmpty())
        assertTrue(plan.arm.isEmpty())
        assertEquals(listOf(7), ids(plan.cancel))
    }

    @Test
    fun `armed and in neither list is cancelled`() {
        val plan = reconcile(book(armed(entry())))

        assertNull(plan.book.get(key))
        assertEquals(listOf(7), ids(plan.cancel))
        assertTrue(plan.showNow.isEmpty())
    }

    @Test
    fun `shown and future is dismissed and armed`() {
        val moved = entry(at = now + 30 * minute)

        val plan = reconcile(book(shown(entry(at = now - minute))), future = listOf(moved))

        assertEquals(listOf(7), ids(plan.dismiss))
        assertEquals(listOf(armed(moved)), plan.arm)
        assertEquals(armed(moved), plan.book.get(key))
        assertTrue(plan.showNow.isEmpty())
    }

    @Test
    fun `shown and due with only the text changed is updated silently`() {
        val e = entry(at = now - minute)
        val renamed = e.copy(title = "새 제목")

        val plan = reconcile(book(shown(e)), due = listOf(renamed))

        assertEquals(listOf(shown(renamed)), plan.update)
        assertEquals(shown(renamed), plan.book.get(key))
        assertTrue(plan.showNow.isEmpty())
        assertTrue(plan.dismiss.isEmpty())
        assertTrue(plan.arm.isEmpty())
    }

    @Test
    fun `shown and due unchanged is left alone`() {
        val e = entry(at = now - minute)

        val plan = reconcile(book(shown(e)), due = listOf(e))

        assertEquals(shown(e), plan.book.get(key))
        assertTrue(plan.arm.isEmpty())
        assertQuiet(plan)
    }

    @Test
    fun `shown and due with a new end refreshes the notification timeout silently`() {
        val e = entry(at = now - minute)

        val plan = reconcile(book(shown(e)), due = listOf(e.copy(end = e.end + minute)))

        assertEquals(listOf(7), ids(plan.update))
        assertTrue(plan.showNow.isEmpty())
    }

    @Test
    fun `shown and due with the start changed is dismissed`() {
        val e = entry(at = now - minute)

        val plan = reconcile(
            book(shown(e)),
            due = listOf(e.copy(at = e.at - minute, start = e.start - minute)),
        )

        assertEquals(listOf(7), ids(plan.dismiss))
        assertNull(plan.book.get(key))
        assertTrue(plan.showNow.isEmpty())
    }

    @Test
    fun `shown and in neither list is dismissed`() {
        val plan = reconcile(book(shown(entry(at = now - minute))))

        assertEquals(listOf(7), ids(plan.dismiss))
        assertNull(plan.book.get(key))
    }

    @Test
    fun `snoozed and future drops the snooze and arms`() {
        val moved = entry(at = now + 30 * minute)

        val plan = reconcile(
            book(snoozed(entry(at = now - minute), now + 5 * minute)),
            future = listOf(moved),
        )

        assertEquals(armed(moved), plan.book.get(key))
        assertEquals(listOf(armed(moved)), plan.arm)
        assertEquals(moved.at, plan.arm.single().fireAt)
        assertTrue(plan.showNow.isEmpty())
    }

    @Test
    fun `snoozed and due with the same start is kept`() {
        val e = entry(at = now - minute)
        val renamed = e.copy(title = "새 제목")

        val plan = reconcile(book(snoozed(e, now + 5 * minute)), due = listOf(renamed))

        val kept = snoozed(renamed, now + 5 * minute)
        assertEquals(kept, plan.book.get(key))
        assertEquals(listOf(kept), plan.arm)
        assertEquals(now + 5 * minute, plan.arm.single().fireAt)
        assertQuiet(plan)
    }

    @Test
    fun `snoozed and due with the start changed is dropped`() {
        val e = entry(at = now - minute)

        val plan = reconcile(
            book(snoozed(e, now + 5 * minute)),
            due = listOf(e.copy(start = e.start + minute)),
        )

        assertNull(plan.book.get(key))
        assertEquals(listOf(7), ids(plan.cancel))
        assertTrue(plan.arm.isEmpty())
    }

    @Test
    fun `snoozed and in neither list is cancelled`() {
        val plan = reconcile(book(snoozed(entry(at = now - minute), now + 5 * minute)))

        assertNull(plan.book.get(key))
        assertEquals(listOf(7), ids(plan.cancel))
    }

    // ── replaceAll: 여러 번 · 경계 ──

    @Test
    fun `future wins when a key is in both lists`() {
        val e = entry()

        val plan = reconcile(book(armed(e)), future = listOf(e), due = listOf(e))

        assertEquals(listOf(armed(e)), plan.arm)
        assertTrue(plan.showNow.isEmpty())
    }

    @Test
    fun `running twice with the same lists never notifies again or drops a snooze`() {
        val missed = entry(key = "a|2026-11-24|10", at = now - minute)
        val snooze = entry(key = "b|2026-11-24|10", at = now - minute)
        val next = entry(key = "c|2026-11-24|10")
        val start = book(armed(missed, 1), snoozed(snooze, now + 5 * minute, 2))
        val future = listOf(next)
        val due = listOf(missed, snooze)

        val first = reconcile(start, future, due)
        val second = reconcile(first.book, future, due)

        assertEquals(listOf(1), ids(first.showNow))
        assertEquals(first.book, second.book)
        assertEquals(first.arm, second.arm)
        assertQuiet(second)
        assertEquals(now + 5 * minute, second.book.get(snooze.key)!!.snoozeAt)
    }

    @Test
    fun `a reminder that fired while the plan was on its way is not shown twice`() {
        // Dart 가 계획을 만든 뒤(future) 네이티브에 닿기 전에 울렸다.
        val e = entry(at = now - 1)

        val afterFire = reconcile(book(shown(e)), future = listOf(e))
        val afterSnooze = reconcile(book(snoozed(e, now + 5 * minute)), future = listOf(e))

        assertEquals(shown(e), afterFire.book.get(key))
        assertTrue(afterFire.arm.isEmpty())
        assertQuiet(afterFire)
        assertEquals(snoozed(e, now + 5 * minute), afterSnooze.book.get(key))
        assertQuiet(afterSnooze)
    }

    @Test
    fun `clock moved back does not arm a shown reminder again`() {
        val e = entry(at = now - minute)
        val back = now - 60 * minute

        val plan = reconcile(book(shown(e)), future = listOf(e), at = back)
        val restored = EventReminderRules.onBoot(book(shown(e)), back)

        assertEquals(shown(e), plan.book.get(key))
        assertTrue(plan.arm.isEmpty())
        assertQuiet(plan)
        assertEquals(shown(e), restored.book.get(key))
        assertTrue(restored.arm.isEmpty())
        assertTrue(restored.showNow.isEmpty())
    }

    @Test
    fun `an armed reminder due just now is still armed, not lost`() {
        val e = entry(at = now - 1)

        assertEquals(listOf(armed(e)), reconcile(book(armed(e)), future = listOf(e)).arm)
        assertEquals(1, reconcile(book(), future = listOf(e)).arm.size)
    }

    @Test
    fun `an event that has already ended is dropped whatever the list says`() {
        val e = entry(at = now - 60 * minute, start = now - 50 * minute, end = now)

        val due = reconcile(book(armed(e)), due = listOf(e))
        val future = reconcile(book(), future = listOf(e))

        assertNull(due.book.get(key))
        assertTrue(due.showNow.isEmpty())
        assertNull(future.book.get(key))
        assertTrue(future.arm.isEmpty())
    }

    @Test
    fun `a shorter event pulls the kept snooze in to its end`() {
        val e = entry(at = now - minute)
        val shorter = e.copy(end = now + 3 * minute)

        val plan = reconcile(book(snoozed(e, now + 5 * minute)), due = listOf(shorter))

        assertEquals(now + 3 * minute, plan.book.get(key)!!.snoozeAt)
    }

    @Test
    fun `removing a record clears both its alarm and its notification`() {
        // 상태를 쓰고 알림을 걷기 전에 죽었을 수 있다 — 어느 상태든 둘 다 걷는다.
        for (r in listOf(
            armed(entry()),
            shown(entry(at = now - minute)),
            snoozed(entry(at = now - minute), now + minute),
        )) {
            val plan = reconcile(book(r))
            assertEquals(listOf(7), ids(plan.cancel))
            assertEquals(listOf(7), ids(plan.dismiss))
        }
    }

    // ── 알림 id ──

    @Test
    fun `ids grow, never repeat after removal and survive a restart`() {
        val a = entry(key = "a|2026-11-24|10")
        val b = entry(key = "b|2026-11-24|10")
        val c = entry(key = "c|2026-11-24|10")

        val one = reconcile(EventReminderBook.of(emptyList(), null), future = listOf(a, b)).book
        val gone = reconcile(one).book
        val restarted = EventReminderBook.of(gone.all(), gone.nextId)
        val two = reconcile(restarted, future = listOf(c, a)).book

        assertEquals(1, one.get(a.key)!!.notifId)
        assertEquals(2, one.get(b.key)!!.notifId)
        assertEquals(setOf(3, 4), two.all().map { it.notifId }.toSet())
    }

    @Test
    fun `the same key keeps its id while its record exists`() {
        val e = entry()
        var book = reconcile(EventReminderBook.of(emptyList(), 5), future = listOf(e)).book
        val id = book.get(key)!!.notifId

        book = EventReminderRules.onFire(book, key, id, e.at, e.at).book
        book = EventReminderRules.onSnooze(book, key, id, e.at + minute).book
        book = reconcile(book, future = listOf(entry(at = now + 90 * minute))).book

        assertEquals(id, book.get(key)!!.notifId)
    }

    @Test
    fun `a lost or stale counter never hands out an id in use`() {
        val used = armed(entry(key = "a|2026-11-24|10"), notifId = 9)

        for (stored in listOf(null, -3, 0, 2)) {
            val plan = reconcile(
                EventReminderBook.of(listOf(used), stored),
                future = listOf(used.entry, entry(key = "b|2026-11-24|10")),
            )
            assertEquals(10, plan.book.get("b|2026-11-24|10")!!.notifId)
        }
    }

    @Test
    fun `the counter wraps without colliding`() {
        val used = armed(entry(key = "a|2026-11-24|10"), notifId = 1)
        val plan = reconcile(
            EventReminderBook.of(listOf(used), Int.MAX_VALUE),
            future = listOf(
                used.entry,
                entry(key = "b|2026-11-24|10"),
                entry(key = "c|2026-11-24|10"),
            ),
        )

        val ids = plan.book.all().map { it.notifId }
        assertEquals(setOf(1, Int.MAX_VALUE, 2), ids.toSet())
        assertEquals(3, ids.size)
    }

    // ── 재부팅 · 업데이트 · 시계 · 시간대 변경 ──

    @Test
    fun `boot shows a missed reminder whose event has not ended`() {
        val e = entry(at = now - minute)

        val plan = EventReminderRules.onBoot(book(armed(e)), now)

        assertEquals(listOf(shown(e)), plan.showNow)
        assertEquals(shown(e), plan.book.get(key))
    }

    @Test
    fun `boot drops a reminder whose event has ended`() {
        val e = entry(at = now - 60 * minute, start = now - 50 * minute, end = now)

        for (r in listOf(armed(e), shown(e), snoozed(e, now))) {
            val plan = EventReminderRules.onBoot(book(r), now)
            assertNull(plan.book.get(key))
            assertTrue(plan.showNow.isEmpty())
            assertTrue(plan.arm.isEmpty())
            assertEquals(listOf(7), ids(plan.dismiss))
        }
    }

    @Test
    fun `boot arms a future reminder again`() {
        val e = entry()

        val plan = EventReminderRules.onBoot(book(armed(e)), now)

        assertEquals(listOf(armed(e)), plan.arm)
        assertEquals(armed(e), plan.book.get(key))
        assertQuiet(plan)
    }

    @Test
    fun `boot keeps a shown record without showing it again`() {
        val e = entry(at = now - minute)

        val plan = EventReminderRules.onBoot(book(shown(e)), now)

        assertEquals(shown(e), plan.book.get(key))
        assertTrue(plan.arm.isEmpty())
        assertQuiet(plan)
    }

    @Test
    fun `boot arms a pending snooze and shows a missed one`() {
        val e = entry(at = now - 10 * minute)

        val pending = EventReminderRules.onBoot(book(snoozed(e, now + minute)), now)
        val missed = EventReminderRules.onBoot(book(snoozed(e, now - minute)), now)

        assertEquals(listOf(snoozed(e, now + minute)), pending.arm)
        assertEquals(now + minute, pending.arm.single().fireAt)
        assertQuiet(pending)
        assertEquals(listOf(shown(e)), missed.showNow)
        assertEquals(shown(e), missed.book.get(key))
    }

    @Test
    fun `clock moved back does not stretch a snooze beyond ten minutes`() {
        val e = entry(at = now - 10 * minute)
        val back = now - 60 * minute

        val plan = EventReminderRules.onBoot(book(snoozed(e, now + 5 * minute)), back)

        assertEquals(back + 10 * minute, plan.arm.single().fireAt)
    }

    @Test
    fun `boot twice shows once`() {
        val e = entry(at = now - minute)

        val first = EventReminderRules.onBoot(book(armed(e)), now)
        val second = EventReminderRules.onBoot(first.book, now)

        assertTrue(second.showNow.isEmpty())
    }

    // ── 울림 ──

    @Test
    fun `fire shows an armed reminder once and marks it shown`() {
        val e = entry(at = now)

        val first = EventReminderRules.onFire(book(armed(e)), key, 7, now, now)
        val again = EventReminderRules.onFire(first.book, key, 7, now, now)

        assertEquals(listOf(shown(e)), first.showNow)
        assertEquals(shown(e), first.book.get(key))
        assertTrue(again.showNow.isEmpty())
        assertEquals(first.book, again.book)
    }

    @Test
    fun `fire shows a snoozed reminder at its snooze time and clears the snooze`() {
        val e = entry(at = now - 10 * minute)

        val plan = EventReminderRules.onFire(book(snoozed(e, now)), key, 7, now, now + 1)

        assertEquals(listOf(shown(e)), plan.showNow)
        assertEquals(shown(e), plan.book.get(key))
    }

    @Test
    fun `fire without a matching record shows nothing`() {
        val e = entry(at = now)
        val gone = EventReminderRules.onFire(book(), key, 7, now, now)
        val otherId = EventReminderRules.onFire(book(armed(e)), key, 6, now, now)
        val otherTime = EventReminderRules.onFire(book(armed(e)), key, 7, now - minute, now)
        val staleAt = EventReminderRules.onFire(book(snoozed(e, now + minute)), key, 7, now, now)

        for (plan in listOf(gone, otherId, otherTime, staleAt)) {
            assertTrue(plan.showNow.isEmpty())
            assertTrue(plan.arm.isEmpty())
        }
        assertEquals(armed(e), otherTime.book.get(key))
        assertEquals(snoozed(e, now + minute), staleAt.book.get(key))
    }

    @Test
    fun `fire at or after the end shows nothing`() {
        val e = entry(at = now - 60 * minute, start = now - 50 * minute, end = now)

        val late = EventReminderRules.onFire(book(armed(e)), key, 7, e.at, now)
        val snooze = EventReminderRules.onFire(book(snoozed(e, now)), key, 7, now, now)

        assertTrue(late.showNow.isEmpty())
        assertTrue(snooze.showNow.isEmpty())
        assertNull(snooze.book.get(key))
    }

    @Test
    fun `fire before its time (clock moved back) arms again instead of losing it`() {
        val e = entry(at = now + minute)

        val plan = EventReminderRules.onFire(book(armed(e)), key, 7, e.at, now)

        assertTrue(plan.showNow.isEmpty())
        assertEquals(listOf(armed(e)), plan.arm)
        assertEquals(armed(e), plan.book.get(key))
    }

    // ── 스누즈 · 닫기 ──

    @Test
    fun `snooze waits ten minutes`() {
        val e = entry(at = now - minute)

        val plan = EventReminderRules.onSnooze(book(shown(e)), key, 7, now)

        val expected = snoozed(e, now + 10 * minute)
        assertEquals(expected, plan.book.get(key))
        assertEquals(listOf(expected), plan.arm)
        assertEquals(listOf(7), ids(plan.dismiss))
    }

    @Test
    fun `snooze past end clamps to end`() {
        val e = entry(at = now - minute, start = now, end = now + 4 * minute)

        val plan = EventReminderRules.onSnooze(book(shown(e)), key, 7, now)

        assertEquals(now + 4 * minute, plan.book.get(key)!!.snoozeAt)
        assertEquals(now + 4 * minute, plan.arm.single().fireAt)
    }

    @Test
    fun `snooze at end drops the reminder`() {
        val e = entry(at = now - 2 * minute, start = now - minute, end = now)

        val plan = EventReminderRules.onSnooze(book(shown(e)), key, 7, now)

        assertNull(plan.book.get(key))
        assertTrue(plan.arm.isEmpty())
        assertEquals(listOf(7), ids(plan.dismiss))
    }

    @Test
    fun `snooze pressed twice or on a replaced notification changes nothing`() {
        val e = entry(at = now - minute)
        val once = snoozed(e, now + 3 * minute)

        val twice = EventReminderRules.onSnooze(book(once), key, 7, now)
        val rearmed = EventReminderRules.onSnooze(book(armed(entry())), key, 7, now)
        val otherId = EventReminderRules.onSnooze(book(shown(e)), key, 6, now)
        val gone = EventReminderRules.onSnooze(book(), key, 7, now)

        assertEquals(once, twice.book.get(key))
        assertEquals(armed(entry()), rearmed.book.get(key))
        assertEquals(shown(e), otherId.book.get(key))
        for (plan in listOf(twice, rearmed, otherId, gone)) assertTrue(plan.arm.isEmpty())
    }

    @Test
    fun `a dismissed (shown) reminder is not popped up by due`() {
        val e = entry(at = now)
        val fired = EventReminderRules.onFire(book(armed(e)), key, 7, now, now).book
        // 닫기 · 밀어 지우기는 기록을 바꾸지 않는다.
        val plan = reconcile(fired, due = listOf(e), at = now + minute)

        assertEquals(shown(e), plan.book.get(key))
        assertTrue(plan.showNow.isEmpty())
        assertTrue(plan.arm.isEmpty())
    }

    // ── 알림 모양 ──

    @Test
    fun `timeout is only set while the event is still running`() {
        val e = entry(end = now + minute)

        assertEquals(minute, EventReminderRules.timeoutAfter(e, now))
        assertNull(EventReminderRules.timeoutAfter(e, now + minute))
        assertNull(EventReminderRules.timeoutAfter(e, now + 2 * minute))
    }

    // ── 열쇠 ──

    @Test
    fun `key is parsed from the right`() {
        assertEquals(
            EventReminderKey("event-1", "2026-11-24"),
            EventReminderRules.parseKey("event-1|2026-11-24|10"),
        )
        assertEquals(
            EventReminderKey("a|b", "2028-02-29"),
            EventReminderRules.parseKey("a|b|2028-02-29|0"),
        )
    }

    @Test
    fun `malformed keys are rejected`() {
        for (bad in listOf(
            null,
            "",
            "event-1",
            "event-1|2026-11-24",
            "|2026-11-24|10",
            "event-1|2026-02-31|10",
            "event-1|2026-13-01|10",
            "event-1|2026-1-1|10",
            "event-1|2026-11-24|",
            "event-1|2026-11-24|-5",
            "event-1|2026-11-24|1x",
            "event-1|2026-11-24|99999999999",
            "event-1|2026-11-24T00:00|10",
            "x".repeat(1000) + "|2026-11-24|10",
        )) {
            assertNull("$bad", EventReminderRules.parseKey(bad))
        }
    }

    // ── 채널 인자 ──

    private fun raw(vararg changes: Pair<String, Any?>): Map<String, Any?> = mapOf(
        "key" to key,
        "at" to now,
        "start" to now + minute,
        "end" to now + 2 * minute,
        "title" to "제목",
        "body" to "글",
    ) + changes

    @Test
    fun `malformed entries are skipped and the rest kept`() {
        val parsed = EventReminderRules.entriesOf(
            listOf(
                raw(),
                null,
                "text",
                raw("key" to "no-parts"),
                raw("at" to "soon"),
                raw("end" to null),
                raw("title" to 3),
                raw("body" to null),
                // 작은 수는 Integer 로 온다.
                raw("key" to "b|2026-11-24|0", "at" to 5),
            ),
        )!!

        assertEquals(listOf(key, "b|2026-11-24|0"), parsed.map { it.key })
        assertEquals(5L, parsed.last().at)
        assertEquals(EventReminderEntry(key, now, now + minute, now + 2 * minute, "제목", "글"), parsed.first())
    }

    @Test
    fun `a list that is not a list is refused`() {
        assertNull(EventReminderRules.entriesOf(null))
        assertNull(EventReminderRules.entriesOf("future"))
        assertNull(EventReminderRules.entriesOf(mapOf("a" to 1)))
        assertEquals(emptyList<EventReminderEntry>(), EventReminderRules.entriesOf(emptyList<Any>()))
    }

    // ── 알람 쪽과 나뉨 ──

    @Test
    fun `store is separate from alarm reminders`() {
        val dir = File("src/main/kotlin/com/karma/walk")
        val prefs = Regex("""const val PREFS = "([^"]+)"""")
        fun nameIn(file: String) = prefs.find(File(dir, file).readText())!!.groupValues[1]

        assertEquals("walk_event_reminders", nameIn("EventReminderStore.kt"))
        assertNotEquals(nameIn("ReminderStore.kt"), nameIn("EventReminderStore.kt"))

        val sources = dir.listFiles()!!.filter { it.name.startsWith("EventReminder") }
        assertTrue(sources.size >= 6)
        for (file in sources) {
            val text = file.readText()
            assertFalse(file.name, Regex(""""walk_reminders"""").containsMatchIn(text))
            assertFalse(
                file.name,
                Regex("""(?<!Event)Reminder(Store|Alarms|Book)\b""").containsMatchIn(text),
            )
        }
    }

    @Test
    fun `alarm reminders do not touch the schedule store`() {
        val dir = File("src/main/kotlin/com/karma/walk")
        for (file in dir.listFiles()!!.filter { it.name.startsWith("Reminder") }) {
            assertFalse(file.name, file.readText().contains("walk_event_reminders"))
        }
    }
}
