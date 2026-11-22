/// 신고 사유(safety 결정 2).
enum ReportReason {
  spam('spam'),
  harassment('harassment'),
  sexual('sexual'),
  scam('scam'),
  minor('minor'),
  other('other');

  const ReportReason(this.wire);

  /// 서버의 `reason` 값.
  final String wire;
}
