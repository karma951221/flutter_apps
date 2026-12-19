import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/translate/translation.dart';

void main() {
  test('뒤집힌 변을 바로잡고 0~1 로 자른다', () {
    const r = TranslateRect(left: 1.2, top: 0.8, right: -0.1, bottom: 0.2);
    expect(
      r.normalized(),
      const TranslateRect(left: 0, top: 0.2, right: 1, bottom: 0.8),
    );
  });

  test('너무 작으면 최소 크기로 넓힌다', () {
    final r = const TranslateRect(
      left: 0.99,
      top: 0.5,
      right: 0.995,
      bottom: 0.5,
    ).normalized();
    expect(r.right - r.left, closeTo(0.05, 1e-9));
    expect(r.bottom - r.top, closeTo(0.05, 1e-9));
    expect(r.right, lessThanOrEqualTo(1));
  });

  test('encode · decode 왕복, 깨진 글은 전체', () {
    const r = TranslateRect(left: 0.1, top: 0.2, right: 0.3, bottom: 0.4);
    expect(TranslateRect.decode(r.encode()), r);
    expect(TranslateRect.decode('x'), TranslateRect.full);
    expect(TranslateRect.decode(null), TranslateRect.full);
  });
}
