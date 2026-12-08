// Claude 비용 관리: 허용 모델 · 가격표(한 곳), 월 예산 파싱, 월 경계(Asia/Seoul), 사용량 장부 인터페이스.
// 가격표에 없는 모델 = 허용 안 됨. Opus · Fable · Mythos 등은 여기 넣지 않는다.

/** USD / 1M 토큰. */
export type ModelPrice = { inputPerM: number; outputPerM: number };

export const claudePrices: Readonly<Record<string, ModelPrice>> = {
  "claude-haiku-5-5": { inputPerM: 0.10, outputPerM: 0.50 },
  "claude-sonnet-5-5": { inputPerM: 2.00, outputPerM: 10.00 },
  "claude-sonnet-5": { inputPerM: 2.00, outputPerM: 10.00 },
};

export const defaultClaudeModel = "claude-haiku-5-5";
/** 월 예산의 위쪽 한계. env 로는 낮추기만 한다. */
export const maxMonthlyBudgetUsd = 30;

/** 정확히 가격표에 있는 문자열만. 접두사 · 날짜 접미사 매칭 없음. */
export function isAllowedClaudeModel(model: string): boolean {
  return Object.hasOwn(claudePrices, model);
}

/** 설정이 잘못됐다(허용 안 되는 모델 등). 조용히 대체하지 않고 실패로 드러낸다. */
export class FeedConfigError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "FeedConfigError";
  }
}

export function assertAllowedClaudeModel(model: string): void {
  if (!isAllowedClaudeModel(model)) {
    throw new FeedConfigError(
      `claude model not allowed: "${model}" (allowed: ${
        Object.keys(claudePrices).join(", ")
      })`,
    );
  }
}

/** 응답 usage 의 토큰 수. 캐시 필드는 입력 단가로 보수적으로 더한다. */
export type TokenUsage = {
  input_tokens?: number;
  output_tokens?: number;
  cache_creation_input_tokens?: number;
  cache_read_input_tokens?: number;
};

const count = (n: unknown) =>
  typeof n === "number" && Number.isFinite(n) && n > 0 ? n : 0;

export function inputTokensOf(u: TokenUsage): number {
  return count(u.input_tokens) + count(u.cache_creation_input_tokens) +
    count(u.cache_read_input_tokens);
}

export function outputTokensOf(u: TokenUsage): number {
  return count(u.output_tokens);
}

export function usageCostUsd(model: string, u: TokenUsage): number {
  assertAllowedClaudeModel(model);
  const p = claudePrices[model];
  return (inputTokensOf(u) * p.inputPerM + outputTokensOf(u) * p.outputPerM) /
    1_000_000;
}

/** 호출 전 최악 비용: 입력 추정 토큰 + max_tokens 전부 출력. */
export function worstCaseCostUsd(
  model: string,
  inputTokensEstimate: number,
  maxOutputTokens: number,
): number {
  return usageCostUsd(model, {
    input_tokens: inputTokensEstimate,
    output_tokens: maxOutputTokens,
  });
}

/**
 * FEED_MONTHLY_BUDGET_USD. 없으면 30, 30 을 넘으면 30, 숫자가 아니거나 0 이하면 0
 * (= Claude 호출 안 함).
 */
export function parseMonthlyBudget(raw: string | undefined): number {
  const v = raw?.trim();
  if (!v) return maxMonthlyBudgetUsd;
  if (!/^[+-]?(\d+\.?\d*|\.\d+)$/.test(v)) return 0;
  const n = Number(v);
  if (!Number.isFinite(n) || n <= 0) return 0;
  return Math.min(n, maxMonthlyBudgetUsd);
}

const seoulOffsetMs = 9 * 60 * 60 * 1000;

/** Asia/Seoul 달력 월의 시작 시각(UTC 로 표현). KST 는 서머타임이 없다. */
export function seoulMonthStart(nowMs: number): Date {
  const k = new Date(nowMs + seoulOffsetMs);
  return new Date(
    Date.UTC(k.getUTCFullYear(), k.getUTCMonth(), 1) - seoulOffsetMs,
  );
}

/** 호출 뒤 정산 값: 응답 usage 로 계산한 실제 토큰 · 비용. */
export type Settlement = {
  inputTokens: number;
  outputTokens: number;
  costUsd: number;
};

/**
 * 판단기가 아는 사용량 장부. 쓰기 전에 예약하고 쓴 뒤에 정산한다.
 * 구현은 FeedStore(DB 함수), 테스트는 가짜.
 */
export interface UsageLedger {
  /**
   * 이번 달(Asia/Seoul) 누적 + worstCostUsd 가 budgetUsd 이하일 때만 최악 비용으로 예약하고
   * 예약 id 를 돌려준다. 넘으면 null. 확인과 예약은 원자적이다. 실패하면 던진다.
   */
  reserve(
    model: string,
    postKey: string | null,
    worstCostUsd: number,
    budgetUsd: number,
  ): Promise<number | null>;
  /** 예약을 실제 비용으로 바꾼다. 하지 못해도 예약(최악 비용)이 남아 보수적이다. */
  settle(id: number, s: Settlement): Promise<void>;
}
