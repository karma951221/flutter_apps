import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/attachment/attachment_loader.dart';
import 'package:walk/presentation/chat/chat_open_requests.dart';

void main() {
  const file = PickedFile(name: 'a.txt', path: '/c/a.txt', sizeBytes: 1);

  test('시드는 듣는 쪽이 없어도 남고 takeSeed 로 한 번 꺼낸다', () {
    final r = ChatOpenRequests();
    const seed = ChatSeed(files: [file]);
    r.seed(seed);
    expect(r.takeSeed(), same(seed));
    expect(r.takeSeed(), isNull);
  });

  test('시드 · 탭 전환 열기는 셸에 탭 전환을 알린다, 그냥 열기는 아니다', () async {
    final r = ChatOpenRequests();
    final tabs = <void>[];
    final opened = <String>[];
    final seeds = <ChatSeed>[];
    r.tabRequests.listen(tabs.add);
    r.requests.listen(opened.add);
    r.seeds.listen(seeds.add);

    r.open('c1');
    r.open('c2', switchTab: true);
    r.seed(const ChatSeed(files: [file]));
    await Future<void>.delayed(Duration.zero);

    expect(opened, ['c1', 'c2']);
    expect(tabs, hasLength(2));
    expect(seeds, hasLength(1));
  });
}
