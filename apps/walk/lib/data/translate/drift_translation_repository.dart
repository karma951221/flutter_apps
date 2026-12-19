import 'dart:async';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../domain/translate/translation.dart';
import '../../domain/translate/translation_parser.dart';
import '../../domain/translate/translation_repository.dart';
import 'database/translate_database.dart';

/// drift 번역 기록. 줄은 건마다 `seq` 순서.
@LazySingleton(as: TranslationRepository)
class DriftTranslationRepository implements TranslationRepository {
  DriftTranslationRepository(this._db);

  final TranslateDatabase _db;

  @override
  Stream<List<Translation>> watchAll() {
    final rows = (_db.select(
      _db.translations,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
    final lines = (_db.select(
      _db.translationLines,
    )..orderBy([(l) => OrderingTerm.asc(l.seq)])).watch();
    return rows.combineLatestLines(lines, (rs, ls) {
      final byId = <String, List<TranslationLineRow>>{};
      for (final l in ls) {
        byId.putIfAbsent(l.translationId, () => []).add(l);
      }
      return [for (final r in rs) _toEntity(r, byId[r.id] ?? const [])];
    });
  }

  @override
  Stream<Translation?> watch(String id) {
    final row = (_db.select(
      _db.translations,
    )..where((t) => t.id.equals(id))).watchSingleOrNull();
    final lines = _linesQuery(id).watch();
    return row.combineLatestLines(
      lines,
      (r, ls) => r == null ? null : _toEntity(r, ls),
    );
  }

  @override
  Future<Translation?> get(String id) async {
    final r = await (_db.select(
      _db.translations,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (r == null) return null;
    return _toEntity(r, await _linesQuery(id).get());
  }

  SimpleSelectStatement<$TranslationLinesTable, TranslationLineRow> _linesQuery(
    String id,
  ) => _db.select(_db.translationLines)
    ..where((l) => l.translationId.equals(id))
    ..orderBy([(l) => OrderingTerm.asc(l.seq)]);

  @override
  Future<void> create(Translation t) =>
      _db.into(_db.translations).insert(_toRow(t));

  @override
  Future<void> setMeta(String id, TranslationMeta meta) =>
      (_db.update(_db.translations)..where((t) => t.id.equals(id))).write(
        TranslationsCompanion(
          srcLang: Value(meta.srcLang),
          kind: Value(meta.kind?.name),
          title: Value(meta.title),
          currency: Value(meta.currency),
        ),
      );

  @override
  Future<void> addLine(String id, int seq, TranslationLine line) => _db
      .into(_db.translationLines)
      .insertOnConflictUpdate(_lineRow(id, seq, line));

  @override
  Future<void> finish(
    String id,
    TranslationStatus status, {
    String note = '',
  }) => (_db.update(_db.translations)..where((t) => t.id.equals(id))).write(
    TranslationsCompanion(status: Value(status.name), note: Value(note)),
  );

  @override
  Future<void> restart(String id, {required String model}) => _db.transaction(
    () async {
      await (_db.delete(
        _db.translationLines,
      )..where((l) => l.translationId.equals(id))).go();
      await (_db.update(_db.translations)..where((t) => t.id.equals(id))).write(
        TranslationsCompanion(
          model: Value(model),
          status: Value(TranslationStatus.streaming.name),
          srcLang: const Value(null),
          kind: const Value(null),
          title: const Value(''),
          currency: const Value(''),
          note: const Value(''),
        ),
      );
    },
  );

  @override
  Future<void> setConversation(String id, String conversationId) =>
      (_db.update(_db.translations)..where((t) => t.id.equals(id))).write(
        TranslationsCompanion(conversationId: Value(conversationId)),
      );

  @override
  Future<void> delete(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.translationLines,
    )..where((l) => l.translationId.equals(id))).go();
    await (_db.delete(_db.translations)..where((t) => t.id.equals(id))).go();
  });

  @override
  Future<void> restore(Translation t) => _db.transaction(() async {
    await _db.into(_db.translations).insertOnConflictUpdate(_toRow(t));
    var seq = 0;
    for (final line in t.lines) {
      await _db
          .into(_db.translationLines)
          .insertOnConflictUpdate(_lineRow(t.id, seq++, line));
    }
  });

  @override
  Future<void> settleInterrupted() => _db.transaction(() async {
    final stuck = await (_db.select(
      _db.translations,
    )..where((t) => t.status.equals(TranslationStatus.streaming.name))).get();
    for (final r in stuck) {
      final hasLines =
          await (_db.select(_db.translationLines)
                ..where(
                  (l) =>
                      l.translationId.equals(r.id) &
                      l.type.isNotValue('section'),
                )
                ..limit(1))
              .getSingleOrNull() !=
          null;
      await finish(
        r.id,
        hasLines ? TranslationStatus.partial : TranslationStatus.failed,
        note: r.note,
      );
    }
  });

  static TranslationsCompanion _toRow(Translation t) =>
      TranslationsCompanion.insert(
        id: t.id,
        createdAt: t.createdAt.toUtc().toIso8601String(),
        photoPath: t.photoPath,
        rect: t.rect.encode(),
        targetLang: t.targetLang,
        model: t.model,
        status: t.status.name,
        srcLang: Value(t.srcLang),
        kind: Value(t.kind?.name),
        title: Value(t.title),
        currency: Value(t.currency),
        note: Value(t.note),
        conversationId: Value(t.conversationId),
      );

  static TranslationLinesCompanion _lineRow(
    String id,
    int seq,
    TranslationLine line,
  ) => switch (line) {
    TranslationItem() => TranslationLinesCompanion.insert(
      translationId: id,
      seq: seq,
      type: 'item',
      orig: line.orig,
      tr: line.tr,
      reading: Value(line.reading),
      desc: Value(line.desc),
      price: Value(line.price),
    ),
    TranslationText() => TranslationLinesCompanion.insert(
      translationId: id,
      seq: seq,
      type: 'text',
      orig: line.orig,
      tr: line.tr,
    ),
    TranslationSection() => TranslationLinesCompanion.insert(
      translationId: id,
      seq: seq,
      type: 'section',
      orig: line.orig,
      tr: line.tr,
    ),
  };

  static Translation _toEntity(
    TranslationRow r,
    List<TranslationLineRow> lines,
  ) => Translation(
    id: r.id,
    createdAt: DateTime.parse(r.createdAt).toLocal(),
    photoPath: r.photoPath,
    rect: TranslateRect.decode(r.rect),
    targetLang: r.targetLang,
    model: r.model,
    status:
        TranslationStatus.values.asNameMap()[r.status] ??
        TranslationStatus.failed,
    srcLang: r.srcLang,
    kind: TranslationKind.values.asNameMap()[r.kind],
    title: r.title,
    currency: r.currency,
    note: r.note,
    conversationId: r.conversationId,
    lines: [
      for (final l in lines)
        switch (l.type) {
          'item' => TranslationLine.item(
            orig: l.orig,
            tr: l.tr,
            reading: l.reading,
            desc: l.desc,
            price: l.price,
          ),
          'section' => TranslationLine.section(orig: l.orig, tr: l.tr),
          _ => TranslationLine.text(orig: l.orig, tr: l.tr),
        },
    ],
  );
}

extension<A> on Stream<A> {
  /// 두 스트림의 최신 값을 묶는다(둘 다 한 번씩 낸 뒤부터).
  Stream<R> combineLatestLines<B, R>(Stream<B> other, R Function(A, B) f) {
    late StreamController<R> out;
    A? a;
    B? b;
    var hasA = false;
    var hasB = false;
    final subs = <StreamSubscription<Object?>>[];
    void emit() {
      if (hasA && hasB) out.add(f(a as A, b as B));
    }

    out = StreamController<R>(
      onListen: () {
        subs
          ..add(
            listen((v) {
              a = v;
              hasA = true;
              emit();
            }, onError: out.addError),
          )
          ..add(
            other.listen((v) {
              b = v;
              hasB = true;
              emit();
            }, onError: out.addError),
          );
      },
      onCancel: () => Future.wait(subs.map((s) => s.cancel())),
    );
    return out.stream;
  }
}
