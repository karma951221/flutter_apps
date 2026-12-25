/// 처음부터 있는 기록 유형. 기본 유형인지는 이름이 아니라 이 id 로 안다.
abstract final class BuiltinRecordTypes {
  static const gift = 'builtin.gift';
  static const congratulation = 'builtin.congratulation';
  static const condolence = 'builtin.condolence';
  static const allowance = 'builtin.allowance';

  /// 보이는 순서대로 (id, 이름, 돈인지).
  static const seeds = [
    (id: gift, name: '선물', isCash: false),
    (id: congratulation, name: '축의금', isCash: true),
    (id: condolence, name: '부의금', isCash: true),
    (id: allowance, name: '용돈', isCash: true),
  ];
}
