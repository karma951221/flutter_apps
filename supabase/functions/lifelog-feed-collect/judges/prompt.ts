// 판단기 프롬프트(한국어). ollama · claude 가 같은 글을 쓴다.

import { FUNNY_TYPES, type JudgeInput, type Judgement } from "./types.ts";

const maxBodyChars = 1500;
const maxComments = 5;
const maxTasteItems = 30;

/** 글 하나의 웃긴 정도를 JSON 한 개로 답하게 한다. */
export function buildJudgePrompt(
  post: JudgeInput,
  tasteSummary: string | null,
): string {
  const lines = [
    "커뮤니티 글 하나를 보고 웃긴 정도를 0~1로 매겨라.",
    "유해한지 · 유익한지 · 정치적인지는 따지지 말고 웃긴가만 본다. 주제 때문에 깎지도 올리지도 않는다.",
    "",
    "점수 기준:",
    "- 0.9 이상: 보자마자 빵 터짐",
    "- 0.7 안팎: 확실히 웃김",
    "- 0.5 안팎: 피식 웃음",
    "- 0.2 이하: 웃음 의도가 없음(정보, 진지한 글, 하소연)",
    "",
    "채점 원칙:",
    "- 비꼬기 · 분노 · 논쟁 · 푸념 자체는 웃음이 아니다. 실제 웃음 포인트(반전, 드립, 상황 개그, 웃긴 짤)가 있을 때만 높게 준다.",
    "- 첨부 이미지(짤)와 본문을 먼저 보고, 댓글은 보조로 본다. 웃음의 중심이 댓글일 때만 댓글을 유형으로 고른다.",
    "",
    "답은 아래 모양의 JSON 한 개만 쓴다. 다른 말은 붙이지 않는다.",
    '{"funny": 0~1 숫자, "types": [유형], "tags": [주제], "reason": "한 문장"}',
    `- types: 웃음 포인트 유형. 다음 중에서만 1개 이상 고른다: ${
      FUNNY_TYPES.join(", ")
    }`,
    "- tags: 글의 주제 명사 1~5개 (예: 고양이, 회사, 게임)",
    "- reason: 무엇이 웃긴지(어느 짤 · 문장 · 댓글의 어떤 점인지) 구체적으로 쓴 한국어 한 문장. '댓글이 웃음을 유발' 같은 뭉뚱그린 말은 쓰지 않는다.",
  ];

  if (tasteSummary) {
    lines.push(
      "",
      `참고: 이 사용자는 이런 글을 좋아함 — ${tasteSummary.trim()}`,
      "취향은 참고만 하고, funny 는 누가 봐도 웃긴 정도인 기본 웃김으로 매긴다.",
    );
  }

  lines.push("", "[글]", `제목: ${post.title}`);
  if (post.board) lines.push(`게시판: ${post.board}`);
  if (post.images.length > 0) {
    lines.push(`이미지: ${post.images.length}장 첨부`);
  }
  lines.push("본문:", truncate(post.bodyText.trim(), maxBodyChars) || "(없음)");

  const comments = post.bestComments.slice(0, maxComments);
  if (comments.length > 0) {
    // 디시 댓글엔 추천 수가 없다. 괄호 숫자는 그 댓글에 달린 답글 수다.
    lines.push("", "반응 많은 댓글 (괄호는 달린 답글 수):");
    for (const c of comments) {
      lines.push(`- ${c.text} (답글 ${c.replies}개)`);
    }
  }
  return lines.join("\n");
}

/** 좋아한 글들로 사용자가 웃기다고 느끼는 것을 짧게 요약하게 한다. */
export function buildTastePrompt(liked: Judgement[], titles: string[]): string {
  const lines = [
    "한 사용자가 '좋아요'를 누른 커뮤니티 글 목록이다.",
    "이 사용자가 무엇을 웃기다고 느끼는지 한국어 3문장 이내로 짧게 요약하라.",
    "요약 문장만 쓰고 머리말 · 목록 · 따옴표는 붙이지 않는다.",
    "",
  ];
  const n = Math.min(maxTasteItems, Math.max(liked.length, titles.length));
  for (let i = 0; i < n; i++) {
    const j = liked[i];
    const parts = [`- ${titles[i] ?? "(제목 없음)"}`];
    if (j) {
      parts.push(`유형: ${j.types.join(", ") || "-"}`);
      parts.push(`주제: ${j.tags.join(", ") || "-"}`);
    }
    lines.push(parts.join(" / "));
  }
  return lines.join("\n");
}

function truncate(s: string, max: number): string {
  return s.length > max ? `${s.slice(0, max)}…` : s;
}
