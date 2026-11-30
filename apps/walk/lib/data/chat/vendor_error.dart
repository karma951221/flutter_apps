import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../domain/chat/chat_model.dart';

/// 벤더 오류 본문에서 꺼낸 값. [message] 는 화면 · 로그용 진단으로 자르고 키처럼 보이는
/// 것을 가린 것([sanitizeChatErrorMessage]).
typedef VendorError = ({String? type, String? code, String? message});

const VendorError _none = (type: null, code: null, message: null);

/// 오류 본문을 읽는 상한. 넘으면 읽지 않고 상태 코드로만 판정하게 한다.
const vendorErrorBodyLimit = 16 * 1024;
const vendorErrorBodyTimeout = Duration(seconds: 2);

/// 오류 응답 본문에서 `error.type` · `error.code` · `error.message` 를 꺼낸다(Anthropic · OpenAI 공통).
///
/// [vendorErrorBodyLimit] 을 넘거나 [vendorErrorBodyTimeout] 안에 끝나지 않거나
/// JSON 이 아니면 모두 null. [abort] 가 끝나면 읽기를 멈춘다. 던지지 않는다.
Future<VendorError> readVendorError(
  http.StreamedResponse response, [
  Future<void>? abort,
]) async {
  final buffer = BytesBuilder(copy: false);
  final done = Completer<bool>();
  void finish(bool complete) {
    if (!done.isCompleted) done.complete(complete);
  }

  late final StreamSubscription<List<int>> sub;
  sub = response.stream.listen(
    (chunk) {
      buffer.add(chunk);
      if (buffer.length > vendorErrorBodyLimit) {
        // 더 받지 않는다 — 넘친 본문은 바로 끊는다.
        unawaited(sub.cancel().catchError((_) {}));
        finish(false);
      }
    },
    onError: (Object _) => finish(false),
    onDone: () => finish(true),
    cancelOnError: true,
  );
  unawaited(abort?.whenComplete(() => finish(false)));
  final complete = await done.future.timeout(
    vendorErrorBodyTimeout,
    onTimeout: () => false,
  );
  unawaited(sub.cancel().catchError((_) {}));
  if (!complete) return _none;
  try {
    return vendorErrorOf(jsonDecode(utf8.decode(buffer.takeBytes())));
  } on FormatException {
    // JSON 이 아니다(UTF-8 이 아닌 것 포함) — 상태 코드로 판정한다.
    return _none;
  }
}

/// 디코드된 `{error: {type, code, message}}` 에서 값을 꺼낸다. String 이 아니면 null.
VendorError vendorErrorOf(Object? json) {
  if (json case {'error': final Map<Object?, Object?> error}) {
    return (
      type: switch (error['type']) {
        final String type => type,
        _ => null,
      },
      code: switch (error['code']) {
        final String code => code,
        _ => null,
      },
      message: switch (error['message']) {
        final String message => sanitizeChatErrorMessage(message),
        _ => null,
      },
    );
  }
  return _none;
}

/// HTTP 오류 응답의 진단.
ChatErrorDetail httpErrorDetail(int status, VendorError error) =>
    ChatErrorDetail(
      stage: ChatErrorStage.http,
      httpStatus: status,
      type: error.type,
      code: error.code,
      message: error.message,
    );

/// 스트림 안 오류 이벤트의 진단.
ChatErrorDetail streamErrorDetail(VendorError error) => ChatErrorDetail(
  stage: ChatErrorStage.stream,
  type: error.type,
  code: error.code,
  message: error.message,
);

/// 연결 · 시간 초과 예외 → network 오류(진단은 예외 종류와 짧은 설명).
ChatModelException networkError(Object error) => ChatModelException(
  ChatModelErrorKind.network,
  detail: chatErrorDetailOf(
    ChatErrorStage.network,
    message: switch (error) {
      TimeoutException(:final message) =>
        'TimeoutException${message == null ? '' : ': $message'}',
      http.ClientException(:final message) => 'ClientException: $message',
      _ => '$error',
    },
  ),
);

/// 이벤트 [event] 를 읽다 난 모양 오류 → server 오류.
ChatModelException parseError(String event, Object error) => ChatModelException(
  ChatModelErrorKind.server,
  detail: chatErrorDetailOf(
    ChatErrorStage.parse,
    message:
        '$event: ${switch (error) {
          // FormatException 의 toString 은 원문(답 글일 수 있다)을 싣는다 — 설명만.
          FormatException(:final message) => 'FormatException: $message',
          _ => '$error',
        }}',
  ),
);

/// 완료 이벤트 없이 끝난 스트림.
const ChatModelException incompleteStreamError = ChatModelException(
  ChatModelErrorKind.network,
  detail: ChatErrorDetail(
    stage: ChatErrorStage.stream,
    message: 'stream ended without a completion event',
  ),
);
