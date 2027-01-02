# 맥북 중계 서버

walk(Life Log)의 Claude 요청을 이 맥북의 Claude Code 로 답한다. API 키 대신 **개인 Claude 구독**의 사용 한도를 쓴다.
설계와 한계는 [기능 문서](../../docs/features/mac-relay/plan.md).

```bash
cd apps/walk/tool/mac_relay
node relay.mjs login       # 중계 전용으로 개인 계정에 로그인(브라우저)
node relay.mjs install     # 백그라운드 등록 · 시작. 코드를 고친 뒤에도 다시 실행한다
node relay.mjs pair        # 폰에 넣을 연결 코드 QR (--text 는 글자, --host <주소> 로 주소 추가)
node relay.mjs status      # 서버 · 계정 · 로그인 만료 · 주소
node relay.mjs uninstall   # 백그라운드 끄기
npm test
```

- 이미 로그인된 다른 Claude 설정 폴더를 쓰려면 `install --config-dir <폴더>`.
- 연결 코드는 비밀번호와 같다. 남에게 보내지 않는다.
- 설정 · 인증서 · 기록은 `~/Library/Application Support/lifelog-relay/` 에 있다. 기록에는 시각 · 결과 · 걸린 시간만 남는다.
