package com.karma.walk

/**
 * 키보드(IME) inset 다시 보내기 규칙(순수). [ImeInsetsResync] 가 쓴다.
 *
 * 엔진의 `ImeSyncDeferringInsetsCallback` 은 IME 애니메이션 동안 insets 를 막아 두고, 끝(`onEnd`)에
 * 애니메이션 시작 무렵 저장한 insets 하나를 다시 보낸다. 애니메이션이 겹치거나(IME 재시작으로 숨김 ·
 * 뜸이 연달아) 최종 insets 가 저장 시점과 어긋나면 그 저장본이 옛 값(키보드 높이)일 수 있고, 그 뒤로
 * 아무도 insets 를 다시 보내지 않으면 키보드가 내려가도 화면이 돌아오지 않는다. 그래서
 *
 * - IME 애니메이션이 끝날 때마다([isIme]) 다음 메시지에서 지금 창의 insets 를 한 번 다시 보낸다.
 * - 질문을 보낼 때(입력칸을 비우며 엔진이 IME 를 재시작할 수 있다) [SEND_RESYNC_DELAYS_MS] 에 나눠 보낸다.
 *
 * 다시 보내는 insets 는 지금 창의 진짜 값이라, 맞는 값이 이미 있으면 화면은 그대로다.
 */
internal object ImeInsetsRules {
    /** 보낸 뒤 다시 보낼 때(ms). 0 은 다음 메시지. 키보드가 숨었다 뜨는 애니메이션(약 200~300ms) 뒤까지. */
    val SEND_RESYNC_DELAYS_MS = longArrayOf(0L, 300L, 800L)

    /** 애니메이션 끝에 다시 보낼 때(ms). */
    val ANIMATION_END_DELAYS_MS = longArrayOf(0L)

    /** 이 애니메이션([typeMask])에 IME([imeMask])가 들어 있나. */
    fun isIme(typeMask: Int, imeMask: Int): Boolean = typeMask and imeMask != 0
}

/**
 * 같은 지연의 다시 보내기를 겹쳐 걸지 않는다. [take] 는 아직 걸려 있지 않은 지연만 돌려주고 건 것으로
 * 적는다. 돌았으면 [ran]. 스레드 안전하지 않다 — 메인 스레드에서만 부른다.
 */
internal class ResyncSlots {
    private val pending = mutableSetOf<Long>()

    fun take(delays: LongArray): List<Long> = delays.filter { pending.add(it) }

    fun ran(delay: Long) {
        pending.remove(delay)
    }

    fun isPending(delay: Long): Boolean = delay in pending
}
