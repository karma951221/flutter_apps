import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/translate/database/translate_database.dart';
import 'package:walk/data/translate/drift_translation_repository.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_parser.dart';

Translation _t(String id, DateTime at) => Translation(
  id: id,
  createdAt: at,
  photoPath: '/p/$id.jpg',
  rect: const TranslateRect(left: 0.1, top: 0.2, right: 0.8, bottom: 0.9),
  targetLang: 'ko',
  model: 'claude-haiku-5-5',
  status: TranslationStatus.streaming,
);

void main() {
  late TranslateDatabase db;
  late DriftTranslationRepository repo;

  setUp(() {
    db = TranslateDatabase(NativeDatabase.memory());
    repo = DriftTranslationRepository(db);
  });

  tearDown(() => db.close());

  test('만들기 · 메타 · 줄 · 끝내기를 그대로 읽는다', () async {
    await repo.create(_t('a', DateTime(2026, 12, 18, 9)));
    await repo.setMeta(
      'a',
      const TranslationMeta(
        srcLang: 'zh-Hant',
        kind: TranslationKind.mixed,
        title: '阿宗',
        currency: 'TWD',
      ),
    );
    await repo.addLine(
      'a',
      0,
      const TranslationLine.section(orig: '麵', tr: '면'),
    );
    await repo.addLine(
      'a',
      1,
      const TranslationLine.item(
        orig: '牛肉麵',
        tr: '우육면',
        reading: '뉴러우몐',
        desc: '국수',
        price: '180',
      ),
    );
    await repo.addLine(
      'a',
      2,
      const TranslationLine.text(orig: '不收卡', tr: '카드 안 됨'),
    );
    await repo.finish('a', TranslationStatus.done, note: '흐림');

    final t = (await repo.get('a'))!;
    expect(t.status, TranslationStatus.done);
    expect(t.srcLang, 'zh-Hant');
    expect(t.kind, TranslationKind.mixed);
    expect(t.title, '阿宗');
    expect(t.note, '흐림');
    expect(t.rect.left, closeTo(0.1, 1e-4));
    expect(t.createdAt, DateTime(2026, 12, 18, 9));
    expect(t.lines, [
      const TranslationLine.section(orig: '麵', tr: '면'),
      const TranslationLine.item(
        orig: '牛肉麵',
        tr: '우육면',
        reading: '뉴러우몐',
        desc: '국수',
        price: '180',
      ),
      const TranslationLine.text(orig: '不收卡', tr: '카드 안 됨'),
    ]);
  });

  test('watchAll 은 최근 것부터, 줄이 바뀌면 다시 낸다', () async {
    await repo.create(_t('old', DateTime(2026, 12, 1)));
    await repo.create(_t('new', DateTime(2026, 12, 18)));
    expect((await repo.watchAll().first).map((t) => t.id), ['new', 'old']);

    final later = repo.watchAll().firstWhere(
      (all) => all.first.lines.isNotEmpty,
    );
    await repo.addLine(
      'new',
      0,
      const TranslationLine.item(orig: 'a', tr: 'b'),
    );
    expect((await later).first.lines, hasLength(1));
  });

  test('restart 는 줄 · 메타를 지우고 받는 중으로', () async {
    await repo.create(_t('a', DateTime(2026)));
    await repo.setMeta('a', const TranslationMeta(srcLang: 'ja'));
    await repo.addLine('a', 0, const TranslationLine.item(orig: 'a', tr: 'b'));
    await repo.finish('a', TranslationStatus.partial, note: 'x');
    await repo.restart('a', model: 'claude-sonnet-5-5');
    final t = (await repo.get('a'))!;
    expect(t.status, TranslationStatus.streaming);
    expect(t.lines, isEmpty);
    expect(t.srcLang, isNull);
    expect(t.note, '');
    expect(t.model, 'claude-sonnet-5-5');
  });

  test('지우기 · 되돌리기 · 대화 잇기', () async {
    await repo.create(_t('a', DateTime(2026)));
    await repo.addLine('a', 0, const TranslationLine.item(orig: 'a', tr: 'b'));
    await repo.setConversation('a', 'conv1');
    final before = (await repo.get('a'))!;
    expect(before.conversationId, 'conv1');

    await repo.delete('a');
    expect(await repo.get('a'), isNull);
    await repo.restore(before);
    expect(await repo.get('a'), before);
  });
}
