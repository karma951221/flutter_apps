package com.karma.walk

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ImeInsetsRulesTest {
    // WindowInsets.Type 값과 같은 모양의 비트(순수 테스트라 상수를 직접 둔다).
    private val ime = 1 shl 3
    private val navigationBars = 1 shl 1

    @Test
    fun `an animation that includes the ime counts`() {
        assertTrue(ImeInsetsRules.isIme(ime, ime))
        assertTrue(ImeInsetsRules.isIme(ime or navigationBars, ime))
        assertFalse(ImeInsetsRules.isIme(navigationBars, ime))
        assertFalse(ImeInsetsRules.isIme(0, ime))
    }

    @Test
    fun `send resync starts on the next message and outlasts a hide-show pair`() {
        val delays = ImeInsetsRules.SEND_RESYNC_DELAYS_MS.toList()
        assertEquals(0L, delays.first())
        assertTrue(delays.last() >= 600L)
        assertEquals(delays.sorted(), delays)
        assertEquals(listOf(0L), ImeInsetsRules.ANIMATION_END_DELAYS_MS.toList())
    }

    @Test
    fun `slots do not stack the same delay until it runs`() {
        val slots = ResyncSlots()

        assertEquals(listOf(0L, 300L, 800L), slots.take(longArrayOf(0L, 300L, 800L)))
        // 50번 연달아 보내도 걸린 지연은 그대로 하나씩.
        repeat(50) { assertEquals(emptyList<Long>(), slots.take(longArrayOf(0L, 300L, 800L))) }

        slots.ran(0L)
        assertFalse(slots.isPending(0L))
        assertTrue(slots.isPending(300L))
        assertEquals(listOf(0L), slots.take(longArrayOf(0L, 300L)))
    }
}
