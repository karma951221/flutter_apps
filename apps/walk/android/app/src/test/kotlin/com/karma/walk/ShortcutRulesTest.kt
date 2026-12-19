package com.karma.walk

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ShortcutRulesTest {
    @Test
    fun `translate shortcut opens translate`() {
        assertEquals("translate", ShortcutRules.targetOf(ShortcutRules.ACTION_TRANSLATE, fromHistory = false))
    }

    @Test
    fun `reopening an old shortcut intent from recents does nothing`() {
        assertNull(ShortcutRules.targetOf(ShortcutRules.ACTION_TRANSLATE, fromHistory = true))
    }

    @Test
    fun `other actions are not shortcuts`() {
        assertNull(ShortcutRules.targetOf("android.intent.action.MAIN", fromHistory = false))
        assertNull(ShortcutRules.targetOf(null, fromHistory = false))
    }
}
