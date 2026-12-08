// 판단기 공통 타입 · 오류. 구현(rules · ollama · claude)은 여기만 import 하고,
// 구현을 고르는 createJudge 는 judge.ts 에 둔다(순환 import 를 피한다).

import type { BestComment } from "../sources/source.ts";

export const FUNNY_TYPES = [
  "짤",
  "댓글",
  "반전",
  "동물",
  "공감",
  "상황",
  "드립",
  "기타",
] as const;

export type FunnyType = typeof FUNNY_TYPES[number];

export type JudgeImage = { mime: string; base64: string };

export type JudgeInput = {
  key: string;
  title: string;
  board: string | null;
  bodyText: string;
  bestComments: BestComment[];
  images: JudgeImage[];
  /** 목록의 추천 수 · 댓글 수. rules 판단기만 쓴다(없으면 0). */
  upvotes?: number;
  commentCount?: number;
};

export type Judgement = {
  key: string;
  funny: number;
  types: string[];
  tags: string[];
  reason: string;
};

/** 서버 꺼짐 · 모델 없음 · 키 오류처럼 글 탓이 아닌 실패. 이번 판단을 통째로 멈춘다. */
export class JudgeUnavailableError extends Error {
  constructor(message: string, options?: ErrorOptions) {
    super(message, options);
    this.name = "JudgeUnavailableError";
  }
}

export interface FeedJudge {
  readonly name: string;
  /** false 면 이미지를 받지 않는다(rules). 없으면 받는다. */
  readonly usesImages?: boolean;
  /** 키마다 결과. null = 그 글만 실패(응답이 엉망 등). */
  judge(
    posts: JudgeInput[],
    tasteSummary: string | null,
  ): Promise<Map<string, Judgement | null>>;
  summarizeTaste(liked: Judgement[], titles: string[]): Promise<string>;
}
