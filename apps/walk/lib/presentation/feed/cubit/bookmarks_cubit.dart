import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/feed/feed_failure.dart';
import '../../../domain/feed/feed_post.dart';
import '../../../domain/feed/feed_repository.dart';
import 'bookmarks_state.dart';
import 'feed_message.dart';

/// 북마크 목록. 해제는 낙관적으로 빼고, 실패하면 제자리에 되돌린다.
class BookmarksCubit extends Cubit<BookmarksState> {
  BookmarksCubit(this._repo) : super(const BookmarksState());

  final FeedRepository _repo;
  final _messages = StreamController<FeedMessage>.broadcast();
  final _removing = <String>{};

  /// 해제 실패 같은 일회성 안내.
  Stream<FeedMessage> get messages => _messages.stream;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failure: null));
    try {
      final items = await _repo.bookmarks();
      if (isClosed) return;
      emit(BookmarksState(items: items, loading: false));
    } on FeedFailure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: f));
    }
  }

  Future<void> remove(FeedPost post) async {
    if (!_removing.add(post.key)) return;
    final at = state.items.indexWhere((p) => p.key == post.key);
    if (at < 0) {
      _removing.remove(post.key);
      return;
    }
    emit(state.copyWith(items: [...state.items]..removeAt(at)));
    try {
      await _repo.setBookmarked(post, false);
    } on FeedFailure {
      if (!isClosed) {
        final items = [...state.items];
        items.insert(at.clamp(0, items.length), post);
        emit(state.copyWith(items: items));
        _messages.add(FeedMessage.bookmarkFailed);
      }
    } finally {
      _removing.remove(post.key);
    }
  }

  @override
  Future<void> close() {
    unawaited(_messages.close());
    return super.close();
  }
}
