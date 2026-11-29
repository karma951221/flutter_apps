package com.karma.walk

import android.os.Build
import android.util.Log
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsAnimation
import androidx.annotation.RequiresApi
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat

/**
 * 키보드가 내려갔는데 엔진에 IME inset(키보드 높이)이 남는 일을 막는다 — 물어보기에서 보낸 뒤 입력 줄
 * 위에 키보드 높이만큼 빈 띠가 남았다(QA 2026-11-29). 규칙은 [ImeInsetsRules].
 *
 * [view] 는 창의 decorView. API 30+ 에서 decorView 에 IME 애니메이션 콜백을 건다 — 엔진의 콜백은
 * FlutterView 에 있어 서로 덮지 않고, `DISPATCH_MODE_CONTINUE_ON_SUBTREE` 라 애니메이션은 그대로
 * FlutterView 까지 내려간다. 부모(여기)의 `onEnd` 가 엔진의 `onEnd` 보다 먼저 불리므로, 다시 보내기는
 * post 로 엔진이 저장본을 보낸 뒤에 한다. API 30 미만은 엔진도 insets 를 막지 않아 걸지 않는다.
 *
 * 다시 보낼 때 `WalkIme` 태그로 창의 IME 상태를 남긴다(기기 재현 때 `adb logcat -s WalkIme`).
 */
internal class ImeInsetsResync(private val view: View) {
    private val slots = ResyncSlots()

    fun install() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            view.setWindowInsetsAnimationCallback(AnimationEnd())
        }
    }

    /** 질문을 보냈다 — [ImeInsetsRules.SEND_RESYNC_DELAYS_MS] 에 나눠 다시 보낸다. */
    fun afterSend() = schedule(ImeInsetsRules.SEND_RESYNC_DELAYS_MS, "send")

    private fun schedule(delays: LongArray, reason: String) {
        for (delay in slots.take(delays)) {
            view.postDelayed({
                slots.ran(delay)
                request("$reason+${delay}ms")
            }, delay)
        }
    }

    private fun request(reason: String) {
        val insets = ViewCompat.getRootWindowInsets(view)
        val ime = insets?.getInsets(WindowInsetsCompat.Type.ime())?.bottom
        val visible = insets?.isVisible(WindowInsetsCompat.Type.ime())
        Log.d(TAG, "resync($reason) imeVisible=$visible imeBottom=$ime")
        ViewCompat.requestApplyInsets(view)
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private inner class AnimationEnd :
        WindowInsetsAnimation.Callback(DISPATCH_MODE_CONTINUE_ON_SUBTREE) {
        override fun onProgress(
            insets: WindowInsets,
            runningAnimations: MutableList<WindowInsetsAnimation>,
        ): WindowInsets = insets

        override fun onEnd(animation: WindowInsetsAnimation) {
            if (ImeInsetsRules.isIme(animation.typeMask, WindowInsets.Type.ime())) {
                schedule(ImeInsetsRules.ANIMATION_END_DELAYS_MS, "imeEnd")
            }
        }
    }

    private companion object {
        const val TAG = "WalkIme"
    }
}
