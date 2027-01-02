import test from 'node:test';
import assert from 'node:assert/strict';
import { accountProblem } from '../src/account.mjs';

const pro = { loggedIn: true, authMethod: 'claude.ai', subscriptionType: 'pro', storedLoginOrganizationUuid: 'org-me' };

test('고정한 개인 계정이면 문제없다', () => assert.equal(accountProblem(pro, 'org-me'), null));
test('로그아웃이면 막는다', () => assert.equal(accountProblem({ loggedIn: false }, 'org-me'), 'signed_out'));
test('Team 계정이면 막는다', () =>
  assert.equal(accountProblem({ ...pro, subscriptionType: 'team' }, 'org-me'), 'work_account'));
test('같은 요금제라도 다른 계정이면 막는다', () =>
  assert.equal(accountProblem({ ...pro, storedLoginOrganizationUuid: 'org-other' }, 'org-me'), 'other_account'));
test('API 키로 과금되는 로그인이면 막는다', () =>
  assert.equal(accountProblem({ ...pro, authMethod: 'api_key' }, 'org-me'), 'not_subscription'));
test('누구 계정인지 모르면 막는다', () =>
  assert.equal(accountProblem({ ...pro, storedLoginOrganizationUuid: undefined }, 'org-me'), 'other_account'));
