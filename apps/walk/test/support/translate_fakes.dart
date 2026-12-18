import 'dart:async';
import 'dart:typed_data';

import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/translate/translate_language.dart';
import 'package:walk/domain/translate/translate_photo_store.dart';
import 'package:walk/domain/translate/translate_settings.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_parser.dart';
import 'package:walk/domain/translate/translation_repository.dart';

class FakeTranslateSettings implements TranslateSettings {
  @override
  TranslateLanguage target = TranslateLanguage.ko;
  @override
  bool accurate = false;
  @override
  bool reading = true;
  @override
  bool dataSaver = false;
  @override
  ChatVendor? consentedVendor;

  @override
  Future<void> setTarget(TranslateLanguage language) async => target = language;
  @override
  Future<void> setAccurate(bool on) async => accurate = on;
  @override
  Future<void> setReading(bool on) async => reading = on;
  @override
  Future<void> setDataSaver(bool on) async => dataSaver = on;
  @override
  Future<void> setConsentedVendor(ChatVendor vendor) async =>
      consentedVendor = vendor;
}

/// 파일 없이 경로만 흉내 낸다. [crops] 에 자르기 인자를 남긴다.
class FakeTranslatePhotoStore implements TranslatePhotoStore {
  final imported = <String>[];
  final deleted = <String>[];
  final crops = <({TranslateRect rect, int maxSide, int quality})>[];

  /// 있으면 import 가 던진다.
  Object? failImport;

  @override
  Future<String> import(String sourcePath, String id) async {
    if (failImport != null) throw failImport!;
    imported.add(sourcePath);
    return '/photos/$id.jpg';
  }

  @override
  Future<Uint8List> crop(
    String photoPath,
    TranslateRect rect, {
    required int maxSide,
    required int quality,
  }) async {
    crops.add((rect: rect, maxSide: maxSide, quality: quality));
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<Uint8List> shrink(String photoPath, {required int maxSide}) async =>
      Uint8List.fromList([4, 5]);

  @override
  Future<void> delete(String id) async => deleted.add(id);

  @override
  Future<int> totalBytes() async => 0;
}

/// [chunks] 를 글 조각으로 내고 [stop] 으로 끝내는 모델. [error] 가 있으면 조각 뒤에 던진다.
/// [hold] 가 있으면 첫 조각 전에 그 Future 를 기다린다(시간 초과 · 취소 시험).
class ScriptedTranslateModel implements ChatModel {
  ScriptedTranslateModel(
    this.chunks, {
    this.stop = StopKind.endTurn,
    this.error,
    this.hold,
    this.usage = const TokenUsage(inputTokens: 1500, outputTokens: 300),
  });

  final List<String> chunks;
  final StopKind stop;
  final Object? error;
  final Future<void>? hold;
  final TokenUsage? usage;
  final requests = <ModelRequest>[];

  @override
  bool get progressNotes => false;

  @override
  ChatVendor get vendor => ChatVendor.anthropic;

  @override
  Future<ModelListResult> listModels(String apiKey) async =>
      const ModelListResult.ok([]);

  @override
  Stream<ModelEvent> stream(ModelRequest request) async* {
    requests.add(request);
    if (hold != null) await hold;
    for (final c in chunks) {
      yield ModelEvent.textDelta(c);
    }
    if (error != null) throw error!;
    yield ModelEvent.completed(
      message: AssistantMessage(parts: [AssistantPart.text(chunks.join())]),
      stop: stop,
      usage: usage,
    );
  }
}

/// 메모리 위 번역 기록 — 위젯 테스트용(drift 스트림 타이머 없이).
class FakeTranslationRepository implements TranslationRepository {
  final _rows = <String, Translation>{};
  final _changes = StreamController<void>.broadcast();

  void put(Translation t) {
    _rows[t.id] = t;
    _changes.add(null);
  }

  List<Translation> get _sorted =>
      _rows.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<List<Translation>> watchAll() => _watch(() => _sorted);

  @override
  Stream<Translation?> watch(String id) => _watch(() => _rows[id]);

  @override
  Future<Translation?> get(String id) async => _rows[id];

  @override
  Future<void> create(Translation translation) async => put(translation);

  @override
  Future<void> setMeta(String id, TranslationMeta meta) async => put(
    _rows[id]!.copyWith(
      srcLang: meta.srcLang,
      kind: meta.kind,
      title: meta.title,
      currency: meta.currency,
    ),
  );

  @override
  Future<void> addLine(String id, int seq, TranslationLine line) async {
    final t = _rows[id]!;
    put(t.copyWith(lines: [...t.lines.take(seq), line]));
  }

  @override
  Future<void> finish(
    String id,
    TranslationStatus status, {
    String note = '',
  }) async => put(_rows[id]!.copyWith(status: status, note: note));

  @override
  Future<void> restart(String id, {required String model}) async => put(
    _rows[id]!.copyWith(
      model: model,
      status: TranslationStatus.streaming,
      lines: const [],
    ),
  );

  @override
  Future<void> setConversation(String id, String conversationId) async =>
      put(_rows[id]!.copyWith(conversationId: conversationId));

  @override
  Future<void> delete(String id) async {
    _rows.remove(id);
    _changes.add(null);
  }

  @override
  Future<void> restore(Translation translation) async => put(translation);

  @override
  Future<void> settleInterrupted() async {}
}
