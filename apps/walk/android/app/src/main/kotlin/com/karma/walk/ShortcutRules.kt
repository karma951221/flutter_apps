package com.karma.walk

import android.content.Intent

/** 앱 바로가기(`res/xml/shortcuts.xml`) 인텐트 → Dart 에 넘길 이름. 순수 규칙이라 JUnit 으로 본다. */
internal object ShortcutRules {
    const val ACTION_TRANSLATE = "com.karma.walk.action.TRANSLATE"

    /**
     * [action] 이 바로가기면 그 이름(`translate`), 아니면 null. 최근 앱에서 다시 연 옛 인텐트
     * ([fromHistory])는 빼다 — 다시 열 때마다 카메라가 뜨지 않게.
     */
    fun targetOf(action: String?, fromHistory: Boolean): String? {
        if (fromHistory) return null
        return when (action) {
            ACTION_TRANSLATE -> "translate"
            else -> null
        }
    }

    fun targetOf(intent: Intent?): String? =
        targetOf(
            intent?.action,
            intent != null && intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0,
        )
}
