import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 읽는 중 · 실패 · 읽음. 목록과 상세 화면이 함께 쓴다.
sealed class Loadable<T> {
  const Loadable();

  T? get valueOrNull => switch (this) {
    Loaded(:final value) => value,
    _ => null,
  };
}

final class Loading<T> extends Loadable<T> {
  const Loading();
}

final class LoadFailed<T> extends Loadable<T> {
  const LoadFailed(this.failure);
  final Failure failure;
}

final class Loaded<T> extends Loadable<T> {
  const Loaded(this.value);
  final T value;
}

/// 저장소의 흐름을 구독하는 cubit. 닫힐 때 모두 끊는다.
mixin StreamSubscriptions<S> on Cubit<S> {
  final _subscriptions = <StreamSubscription<Object?>>[];

  void listenTo<T>(Stream<T> stream, void Function(T value) onData) =>
      _subscriptions.add(stream.listen(onData));

  /// 끊는 즉시 이벤트가 멈추므로 `cancel()` 을 기다리지 않는다.
  /// 위젯 테스트의 가짜 시계에서는 drift 구독의 `cancel()` 이 끝나지 않는다.
  void cancelSubscriptions() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    _subscriptions.clear();
  }

  @override
  Future<void> close() {
    cancelSubscriptions();
    return super.close();
  }
}

/// 한 번 읽은 뒤의 실패는 보던 내용을 지우지 않는다.
Loadable<T> nextLoadable<T>(Loadable<T> current, Result<T> result) =>
    switch (result) {
      Ok(:final value) => Loaded(value),
      Err(:final failure) =>
        current is Loaded<T> ? current : LoadFailed(failure),
    };
