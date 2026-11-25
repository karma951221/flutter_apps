package com.karma.walk

import android.content.Context
import android.text.format.DateFormat
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * `walk/event_reminders` ↔ Dart 일정 알림. 메인 엔진(`MainActivity`)과 헤드리스 엔진
 * (`BackgroundDispatcher`) 양쪽에 붙는다. 시각은 epoch millis.
 *
 * - `replaceAll` ← `{future, due}`, 항목은 `{key, at, start, end, atWall, startWall, title, body}`:
 *   저장한 기록과 견준다([EventReminderRules.reconcile]). `atWall` · `startWall` 은 `yyyy-MM-ddTHH:mm`.
 *   목록이 아니면 `bad_args`. 틀린 항목이 있거나(그 기록은 건드리지 않는다) 저장 · 걸기 · 띄우기에 실패한
 *   것이 있으면 나머지를 마치고 `not_armed`.
 * - `is24Hour` → 기기의 24시간제 설정(알림 글의 시각 모양)
 * - `scheduled` → `[{key, at, state}]`(디버그 · 테스트용)
 * - `takeOpen` → `{eventId, day}`: 알림을 눌러 앱을 열었다([pendingOpen], 읽으면 지운다). 아니면 null
 */
internal class EventReminderChannel private constructor(private val context: Context) :
    MethodChannel.MethodCallHandler {
    companion object {
        const val NAME = "walk/event_reminders"
        private const val TAG = "WalkEventReminders"

        /** 알림을 눌러 [MainActivity] 가 열렸다. Dart 가 `takeOpen` 으로 읽으면 지운다. 메인 스레드. */
        var pendingOpen: EventReminderKey? = null

        fun attach(context: Context, messenger: BinaryMessenger) {
            MethodChannel(messenger, NAME)
                .setMethodCallHandler(EventReminderChannel(context.applicationContext))
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "replaceAll" -> replaceAll(call, result)
                "is24Hour" -> result.success(DateFormat.is24HourFormat(context))
                "scheduled" -> result.success(
                    EventReminderStore.read(context).all().map {
                        mapOf(
                            "key" to it.key,
                            "at" to it.entry.at,
                            "state" to EventReminderStore.stateName(it.state),
                        )
                    },
                )
                "takeOpen" -> {
                    val open = pendingOpen
                    pendingOpen = null
                    result.success(open?.let { mapOf("eventId" to it.eventId, "day" to it.day) })
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("failed", e.message, null)
        }
    }

    private fun replaceAll(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *>
        val future = EventReminderRules.entriesOf(args?.get("future"))
        val due = EventReminderRules.entriesOf(args?.get("due"))
        if (args == null || future == null || due == null) {
            result.error("bad_args", "replaceAll needs future, due lists", null)
            return
        }
        if (future.isBroken || due.isBroken) Log.w(TAG, "skipped malformed entries")
        if (EventReminderAlarms.replaceAll(context, future, due)) {
            result.success(null)
        } else {
            result.error("not_armed", "some reminders could not be read, saved, armed or shown", null)
        }
    }
}
