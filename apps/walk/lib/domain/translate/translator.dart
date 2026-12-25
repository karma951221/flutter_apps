import 'dart:async';

import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../chat/attachment/chat_attachment.dart';
import '../chat/chat_connection.dart';
import '../chat/chat_model.dart';
import '../chat/chat_model_catalog.dart';
import '../chat/chat_model_rules.dart';
import '../chat/chat_settings.dart';
import '../chat/chat_usage_log.dart';
import '../chat/chat_vendor.dart';
import 'translate_language.dart';
import 'translate_photo_store.dart';
import 'translate_prompt.dart';
import 'translate_settings.dart';
import 'translation.dart';
import 'translation_parser.dart';
import 'translation_repository.dart';

part 'translator.freezed.dart';

/// 사진 번역을 쓸 수 있나 — 키 · 연결 · 동의.
@freezed
sealed class TranslateAvailability with _$TranslateAvailability {
  /// 키가 없거나 연결이 없다 — 키 안내를 보인다.
  const factory TranslateAvailability.noKey() = TranslateNoKey;

  /// [vendor] 로 사진을 보내는 동의가 없다 — 처음 번역할 때 한 번 묻는다.
  const factory TranslateAvailability.needsConsent(ChatVendor vendor) =
      TranslateConsentNeeded;

  const factory TranslateAvailability.ready(ChatVendor vendor) = TranslateReady;
}

/// 사진 번역 실행기 — 설계 §5 · §6.
///
/// 요청 스트림은 화면이 아니라 여기서 쥔다(화면을 닫아도 끝까지 받아 저장한다). 동시에 한 건만 받는다 —
/// 새로 시작하면 앞 건은 받은 데까지 [TranslationStatus.partial] 로 끝난다. 받는 동안 줄마다 저장소에 쓰고,
/// 화면은 저장소를 본다. **던지지 않는다** — 실패는 그 건의 상태로 남는다.
@lazySingleton
class Translator {
  Translator(
    this._registry,
    this._chat,
    this._catalog,
    this._settings,
    this._repository,
    this._photos,
    this._usage,
    this._ids,
    this._clock,
  );

  final ChatModelRegistry _registry;
  final ChatSettings _chat;
  final ChatModelCatalog _catalog;
  final TranslateSettings _settings;
  final TranslationRepository _repository;
  final TranslatePhotoStore _photos;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;

  /// 글 4,000 + 생각 몫 1,024. 고른 Claude 가 생각을 끌 수 없는 모델(Sonnet 5.6 등)이면
  /// 생각이 이 상한을 나눠 쓴다(공식 이전 가이드의 권장 여유).
  static const maxOutputTokens = 4000 + 1024;

  /// 첫 응답 조각까지(설계 §6 — 물어보기 어댑터의 60초는 여행자에게 길다).
  Duration firstByteTimeout = const Duration(seconds: 10);

  /// 조각 사이.
  Duration idleTimeout = const Duration(seconds: 30);

  _Run? _current;

  /// 지금 받고 있는 건의 id.
  String? get runningId => _current?.id;

  /// 키 · 연결 · 동의. 던지지 않는다.
  Future<TranslateAvailability> availability() async {
    try {
      final vendor = _chat.connectedVendor;
      if (vendor == null || !await _chat.hasApiKey()) {
        return const TranslateAvailability.noKey();
      }
      if (_settings.consentedVendor != vendor) {
        return TranslateAvailability.needsConsent(vendor);
      }
      return TranslateAvailability.ready(vendor);
    } catch (_) {
      return const TranslateAvailability.noKey();
    }
  }

  Future<void> consent(ChatVendor vendor) async {
    try {
      await _settings.setConsentedVendor(vendor);
    } catch (_) {}
  }

  /// [sourcePath] 를 들여와 새 건을 만들고 받기 시작한다. 만든 id(사진을 못 들여오면 null).
  /// 준비가 안 됐으면(키 · 동의) 만들지 않는다 — 화면이 먼저 [availability] 를 본다.
  Future<String?> start(String sourcePath, TranslateRect rect) async {
    final ready = await availability();
    if (ready is! TranslateReady) return null;
    final id = _ids.newId();
    final String photoPath;
    try {
      photoPath = await _photos.import(sourcePath, id);
    } catch (_) {
      return null;
    }
    final model = _modelFor(ready.vendor);
    try {
      await _repository.create(
        Translation(
          id: id,
          createdAt: _clock.now(),
          photoPath: photoPath,
          rect: rect.normalized(),
          targetLang: _settings.target.code,
          model: model,
          status: TranslationStatus.streaming,
        ),
      );
    } catch (_) {
      unawaited(_photos.delete(id).catchError((_) {}));
      return null;
    }
    unawaited(_run(id, ready.vendor, model));
    return id;
  }

  /// [다시] — 같은 사진 · 영역으로 받는다. [accurate] 를 주면 그 모델로(결과 화면의 "더 정확하게").
  Future<bool> retry(String id, {bool? accurate}) async {
    final ready = await availability();
    if (ready is! TranslateReady) return false;
    final model = _modelFor(ready.vendor, accurate: accurate);
    // 같은 건을 받는 중이면 멈추고, 그 실행의 마무리(finish)가 새 실행을 덮지 않게 한다.
    final running = _current;
    if (running != null && running.id == id) {
      running
        ..superseded = true
        ..cancel();
    }
    try {
      await _repository.restart(id, model: model);
    } catch (_) {
      return false;
    }
    unawaited(_run(id, ready.vendor, model));
    return true;
  }

  /// 받는 중이면 멈춘다 — 받은 데까지 남는다.
  void cancel(String id) {
    final run = _current;
    if (run != null && run.id == id) run.cancel();
  }

  /// 앱 시작 때 — 지난번에 받던 중 끊긴 건 정리.
  Future<void> settleInterrupted() async {
    try {
      await _repository.settleInterrupted();
    } catch (_) {}
  }

  String _modelFor(ChatVendor vendor, {bool? accurate}) {
    final models = _catalog.vendor == vendor ? _catalog.models : <ModelInfo>[];
    if (accurate ?? _settings.accurate) {
      final pick = recommendedModelOf(vendor, models);
      final info = pick == null ? null : _catalog.find(pick);
      if (pick != null && (info == null || supportsImagesOf(vendor, info))) {
        return pick;
      }
      if (vendor == ChatVendor.anthropic) return accurateFallback;
    }
    return draftModelOf(vendor, models);
  }

  /// 목록이 없을 때 Claude 의 "정확하게".
  static const accurateFallback = 'claude-sonnet-5-5';

  Future<void> _run(String id, ChatVendor vendor, String model) async {
    _current?.cancel();
    final run = _Run(id);
    _current = run;
    final parser = TranslationStreamParser();
    var seq = 0;
    var status = TranslationStatus.failed;
    try {
      final apiKey = await _chat.apiKey();
      final row = await _repository.get(id);
      if (apiKey == null || row == null) return;
      final saver = _settings.dataSaver;
      final image = await _photos.crop(
        row.photoPath,
        row.rect,
        maxSide: saver ? saverMaxSide : sendMaxSide,
        quality: saver ? saverQuality : sendQuality,
      );
      if (run.cancelled) return;
      final target =
          TranslateLanguage.ofCode(row.targetLang) ??
          TranslateLanguage.fallback;
      final request = ModelRequest(
        apiKey: apiKey,
        model: model,
        system: TranslatePrompt.system,
        messages: [
          ChatMessage.user(
            TranslatePrompt.tail(target, reading: _settings.reading),
            attachments: [
              ChatAttachment.image(
                name: 'photo.jpg',
                mediaType: 'image/jpeg',
                bytes: image,
              ),
            ],
          ),
        ],
        tools: const [],
        maxOutputTokens: maxOutputTokens,
        thinking: false,
      );

      Future<void> handle(List<TranslationParseEvent> events) async {
        for (final e in events) {
          if (run.superseded) return;
          switch (e) {
            case ParsedMeta(:final meta):
              await _repository.setMeta(id, meta);
            case ParsedLine(:final line):
              await _repository.addLine(id, seq++, line);
            case ParsedSpecial() || ParsedEnd():
              break;
          }
        }
      }

      ModelCompleted? done;
      await for (final event in _timed(
        _registry.of(vendor).stream(request),
        run,
      )) {
        switch (event) {
          case ModelTextDelta(:final text):
            await handle(parser.add(text));
          case ModelCompleted():
            done = event;
          default:
            break;
        }
      }
      await handle(parser.close());
      if (done != null) _recordUsage(vendor, model, done);
      status = run.cancelled
          ? _cut(parser)
          : parser.outcome(done?.stop ?? StopKind.other);
    } on ChatModelException catch (e) {
      if (e.kind == ChatModelErrorKind.invalidKey) {
        final key = await _chat.apiKey().catchError((_) => null);
        if (key != null) {
          unawaited(
            _chat
                .setKeyStatus(ChatKeyStatus.invalid, forKey: key)
                .catchError((_) {}),
          );
        }
      }
      status = _cut(parser);
    } catch (_) {
      // 시간 초과 · 사진 · 저장 오류.
      status = _cut(parser);
    } finally {
      if (identical(_current, run)) _current = null;
      if (!run.superseded) {
        try {
          await _repository.finish(id, status, note: parser.note);
        } catch (_) {}
      }
    }
  }

  /// 도중에 끊겼다 — 받은 게 있으면 partial.
  static TranslationStatus _cut(TranslationStreamParser p) =>
      p.lines.any((l) => l is! TranslationSection)
      ? TranslationStatus.partial
      : TranslationStatus.failed;

  /// 첫 조각은 [firstByteTimeout], 그 뒤 조각 사이는 [idleTimeout]. 취소되면 끊는다.
  Stream<ModelEvent> _timed(Stream<ModelEvent> source, _Run run) {
    late StreamController<ModelEvent> out;
    StreamSubscription<ModelEvent>? sub;
    Timer? timer;

    void arm(Duration d) {
      timer?.cancel();
      timer = Timer(d, () {
        unawaited(sub?.cancel());
        out
          ..addError(TimeoutException('translate', d))
          ..close();
      });
    }

    out = StreamController<ModelEvent>(
      onListen: () {
        arm(firstByteTimeout);
        sub = source.listen(
          (e) {
            if (out.isClosed) return;
            arm(idleTimeout);
            out.add(e);
          },
          onError: (Object e, StackTrace s) {
            timer?.cancel();
            if (!out.isClosed) {
              out
                ..addError(e, s)
                ..close();
            }
          },
          onDone: () {
            timer?.cancel();
            if (!out.isClosed) out.close();
          },
        );
        run.onCancel = () {
          timer?.cancel();
          unawaited(sub?.cancel());
          if (!out.isClosed) out.close();
        };
      },
      // 원래 스트림의 취소를 기다리지 않는다 — 멈춘 어댑터면 끝나지 않아 받는 쪽이 같이 멈춘다.
      onCancel: () {
        timer?.cancel();
        unawaited(sub?.cancel());
      },
    );
    return out.stream;
  }

  void _recordUsage(ChatVendor vendor, String model, ModelCompleted event) {
    final usage = event.usage;
    if (usage == null) return;
    final record = ChatUsageRecord(
      at: _clock.now(),
      questionKey: _ids.newId(),
      vendor: vendor,
      model: model,
      fastMode: false,
      purpose: ChatUsagePurpose.translate,
      round: 1,
      temporary: false,
      inputTokens: usage.inputTokens,
      outputTokens: usage.outputTokens,
      cacheReadTokens: usage.cacheReadTokens,
      cacheWriteTokens: usage.cacheWriteTokens,
      reasoningTokens: usage.reasoningTokens,
    );
    unawaited(_usage.record(record).catchError((_) {}));
  }
}

class _Run {
  _Run(this.id);

  final String id;
  bool cancelled = false;

  /// 같은 건의 새 실행([Translator.retry])이 이어받았다 — 이 실행은 더 쓰지 않는다.
  bool superseded = false;
  void Function()? onCancel;

  void cancel() {
    if (cancelled) return;
    cancelled = true;
    onCancel?.call();
  }
}
