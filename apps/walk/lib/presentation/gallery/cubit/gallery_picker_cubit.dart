import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/gallery/gallery_library.dart';
import '../../diary/media_picker.dart';
import '../../lock/media_pick_guard.dart';
import 'gallery_picker_state.dart';

/// 앱 안 사진 고르기. 최대 [limit] 개를 고른 순서대로 돌려준다. [limit] 이 1 이면 누를 때마다 바뀐다.
class GalleryPickerCubit extends Cubit<GalleryPickerState> {
  GalleryPickerCubit(
    this._library,
    this._guard, {
    required this.limit,
    required this.videos,
  }) : super(const GalleryPickerState());

  static const pageSize = 90;

  final GalleryLibrary _library;

  /// 권한 창 · 사진 더 허용 창으로 나가는 동안 일기를 다시 잠그지 않는다.
  final MediaPickGuard _guard;
  final int limit;
  final bool videos;

  bool _loadingMore = false;

  Future<void> load() async =>
      _open(await _guard.run(_library.requestAccess).catchError(_denied));

  /// 설정에서 돌아왔을 때 — 다시 묻지 않고 바뀐 권한만 반영한다.
  Future<void> recheck() async {
    if (state.status != GalleryStatus.denied) return;
    final access = await _library.currentAccess().catchError(_denied);
    if (access != GalleryAccess.denied) await _open(access);
  }

  /// 일부 허용에서 볼 사진을 더 고르고 다시 읽는다.
  Future<void> manageAccess() async {
    await _guard.run(_library.manageAccess).catchError((Object _) {});
    await _open(await _library.currentAccess().catchError(_denied));
  }

  static GalleryAccess _denied(Object _) => GalleryAccess.denied;

  Future<void> _open(GalleryAccess access) async {
    if (isClosed) return;
    if (access == GalleryAccess.denied) {
      emit(state.copyWith(status: GalleryStatus.denied));
      return;
    }
    try {
      final albums = await _library.albums(videos: videos);
      if (isClosed) return;
      emit(
        state.copyWith(
          limitedAccess: access == GalleryAccess.limited,
          albums: albums,
        ),
      );
      final first = albums.firstOrNull;
      if (first == null) {
        emit(
          state.copyWith(
            status: GalleryStatus.ready,
            album: null,
            assets: const [],
            reachedEnd: true,
          ),
        );
        return;
      }
      await _show(first);
    } on Object {
      if (!isClosed) emit(state.copyWith(status: GalleryStatus.failed));
    }
  }

  Future<void> selectAlbum(GalleryAlbum album) async {
    if (album == state.album) return;
    try {
      await _show(album);
    } on Object {
      if (!isClosed) emit(state.copyWith(status: GalleryStatus.failed));
    }
  }

  Future<void> _show(GalleryAlbum album) async {
    emit(state.copyWith(album: album, assets: const [], reachedEnd: false));
    final page = await _library.assets(album, start: 0, end: pageSize);
    // 읽는 사이 다른 앨범으로 넘어갔다.
    if (isClosed || state.album != album) return;
    emit(
      state.copyWith(
        status: GalleryStatus.ready,
        assets: page,
        reachedEnd: page.length < pageSize,
        focused: state.selected.lastOrNull ?? page.firstOrNull,
      ),
    );
  }

  Future<void> loadMore() async {
    final album = state.album;
    if (_loadingMore ||
        album == null ||
        state.reachedEnd ||
        state.assets.isEmpty) {
      return;
    }
    _loadingMore = true;
    try {
      final start = state.assets.length;
      final page = await _library.assets(
        album,
        start: start,
        end: start + pageSize,
      );
      if (isClosed || state.album != album || state.assets.length != start) {
        return;
      }
      emit(
        state.copyWith(
          assets: [...state.assets, ...page],
          reachedEnd: page.length < pageSize,
        ),
      );
    } on Object {
      // 이미 보이는 것은 두고, 다시 내리면 또 읽는다.
    } finally {
      _loadingMore = false;
    }
  }

  /// 고르거나 뺀다. 한도가 차서 고르지 못했으면 false.
  bool toggle(GalleryAsset asset) {
    final selected = state.selected;
    if (selected.contains(asset)) {
      final left = [
        for (final a in selected)
          if (a != asset) a,
      ];
      emit(state.copyWith(selected: left, focused: left.lastOrNull ?? asset));
      return true;
    }
    if (limit > 1 && selected.length >= limit) return false;
    emit(
      state.copyWith(
        selected: [if (limit > 1) ...selected, asset],
        focused: asset,
      ),
    );
    return true;
  }

  /// 고른 것의 원본을 가져온다. 그새 지워진 것은 뺀다.
  Future<List<PickedMedia>> confirm() async {
    emit(state.copyWith(confirming: true));
    final picked = <PickedMedia>[];
    try {
      for (final asset in state.selected) {
        final path = await _library.originalPath(asset);
        if (path != null) picked.add((path: path, kind: asset.kind));
      }
    } finally {
      if (!isClosed) emit(state.copyWith(confirming: false));
    }
    return picked;
  }
}
