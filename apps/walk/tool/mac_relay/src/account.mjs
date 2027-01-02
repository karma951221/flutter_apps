// 어느 계정으로 답하는지 확인한다. 개인 일기가 회사(Team) 계정으로 나가지 않게, 모르면 막는다.
import { execFile } from 'node:child_process';

const personalPlans = new Set(['pro', 'max', 'ultra']);

/** 쓸 수 있으면 null, 아니면 이유 코드. */
export function accountProblem(status, pinnedOrg) {
  if (!status?.loggedIn) return 'signed_out';
  if (status.authMethod !== 'claude.ai') return 'not_subscription';
  if (!personalPlans.has(status.subscriptionType)) return 'work_account';
  if (!pinnedOrg || status.storedLoginOrganizationUuid !== pinnedOrg) return 'other_account';
  return null;
}

export const accountMessages = {
  signed_out: '맥북의 Claude 로그인이 끊겼어요. 맥북에서 다시 로그인해 주세요.',
  not_subscription: '맥북의 Claude 가 구독이 아닌 방식으로 로그인돼 있어요.',
  work_account: '맥북의 Claude 가 개인 구독 계정이 아니에요.',
  other_account: '맥북의 Claude 계정이 처음 연결한 계정과 달라요.',
};

export function readAccount(claudePath, env) {
  return new Promise((resolve) => {
    execFile(claudePath, ['auth', 'status'], { env, timeout: 15000 }, (_error, stdout) => {
      try {
        resolve(JSON.parse(stdout));
      } catch {
        resolve(null);
      }
    });
  });
}
