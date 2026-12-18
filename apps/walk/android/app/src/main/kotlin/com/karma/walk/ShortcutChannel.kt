package com.karma.walk

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * `walk/shortcut` ↔ Dart `ChannelAppShortcuts`.
 *
 * - `take` → String?: 앱 바로가기로 열렸으면 그 이름(`translate`). 읽으면 지운다([pending]).
 */
internal object ShortcutChannel : MethodChannel.MethodCallHandler {
    const val NAME = "walk/shortcut"

    /** 바로가기를 눌러 [MainActivity] 가 열렸다. 메인 스레드. */
    var pending: String? = null

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, NAME).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "take" -> {
                val target = pending
                pending = null
                result.success(target)
            }
            else -> result.notImplemented()
        }
    }
}
