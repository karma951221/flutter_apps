package com.karma.walk

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.text.format.DateFormat
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.TextClock
import android.widget.TextView
import androidx.activity.ComponentActivity
import androidx.activity.addCallback
import com.gdelataillade.alarm.alarm.AlarmReceiver
import com.gdelataillade.alarm.alarm.AlarmService

/**
 * 잠금 화면 위에 바로 뜨는 알람 울림 화면. 잠금을 풀지 않고 끄거나 미룬다.
 *
 * 전에는 전체 화면 알림이 `MainActivity` 를 열었고, 잠금 위 표시 · 화면 켜기는 액티비티가 STARTED 가
 * 된 뒤에야 포크 플러그인이 켜서 너무 늦었다. 이 화면은 매니페스트에서 처음부터 잠금 위로 뜬다.
 * Flutter 엔진을 쓰지 않아 앱이 꺼져 있어도 바로 뜨고, 앱 내용(일기 등)은 잠금 위에 드러나지 않는다.
 *
 * 버튼은 알림의 버튼과 같은 방송([AlarmReceiver])을 보낸다. 보여 줄 알람은 늘
 * [AlarmService.currentRingIntent] 에서 읽는다 — 알림 · 앱 · 자동 멈춤으로 끝나면 닫히고, 같은 시각의
 * 다음 알람이 이어 울리면 그 알람으로 바뀐다.
 */
class AlarmRingActivity : ComponentActivity() {
    private companion object {
        const val REFRESH_MILLIS = 250L
    }

    private val handler = Handler(Looper.getMainLooper())
    private var shown: Intent? = null

    private val refresh = object : Runnable {
        override fun run() {
            val current = AlarmService.currentRingIntent
            if (current == null) {
                finishAndRemoveTask()
                return
            }
            if (current !== shown) show(current)
            handler.postDelayed(this, REFRESH_MILLIS)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O_MR1) {
            // 매니페스트 showWhenLocked · turnScreenOn 은 8.1 부터.
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
            )
        }
        // 뒤로가기로는 닫히지 않는다 — 끄거나 미뤄야 닫힌다(앱 안 울림 화면과 같다).
        onBackPressedDispatcher.addCallback(this) {}
        setContentView(R.layout.alarm_ring)
        // TextClock 의 12시간제 기본 모양에는 오전/오후가 없다. 24시간제는 기기 설정을 따라 기본 모양으로.
        val locale = resources.configuration.locales[0]
        findViewById<TextClock>(R.id.alarm_ring_time).format12Hour =
            DateFormat.getBestDateTimePattern(locale, "hm")
    }

    override fun onStart() {
        super.onStart()
        refresh.run()
    }

    override fun onStop() {
        handler.removeCallbacks(refresh)
        super.onStop()
    }

    private fun show(ring: Intent) {
        shown = ring
        val id = ring.getIntExtra(AlarmService.EXTRA_ALARM_ID, 0)
        findViewById<TextView>(R.id.alarm_ring_title).text =
            ring.getStringExtra(AlarmService.EXTRA_ALARM_TITLE)
        bind(
            R.id.alarm_ring_stop,
            ring.getStringExtra(AlarmService.EXTRA_ALARM_STOP_LABEL),
            AlarmReceiver.ACTION_ALARM_STOP,
            id,
        )
        // 스누즈 한도를 다 썼으면 라벨이 없다 — 끄기만 전체 폭으로.
        bind(
            R.id.alarm_ring_snooze,
            ring.getStringExtra(AlarmService.EXTRA_ALARM_SNOOZE_LABEL),
            AlarmReceiver.ACTION_ALARM_SNOOZE,
            id,
        )
    }

    /** 누른 뒤 화면은 [refresh] 가 닫는다 — 처리되지 않았으면 남아 다시 누를 수 있다. */
    private fun bind(viewId: Int, label: String?, action: String, alarmId: Int) {
        val button = findViewById<Button>(viewId)
        button.visibility = if (label == null) View.GONE else View.VISIBLE
        button.text = label
        button.setOnClickListener {
            sendBroadcast(
                Intent(this, AlarmReceiver::class.java).setAction(action).putExtra("id", alarmId),
            )
        }
    }
}
