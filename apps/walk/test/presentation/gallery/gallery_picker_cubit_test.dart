import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/diary/entity/entry_media.dart';
import 'package:walk/domain/gallery/gallery_library.dart';
import 'package:walk/presentation/gallery/cubit/gallery_picker_cubit.dart';
import 'package:walk/presentation/gallery/cubit/gallery_picker_state.dart';
import 'package:walk/presentation/lock/media_pick_guard.dart';

import '../../support/fake_gallery.dart';

void main() {
  late FakeGallery gallery;

  setUp(() => gallery = FakeGallery());

  GalleryPickerCubit build({int limit = 3, bool videos = true}) {
    final cubit = GalleryPickerCubit(
      gallery,
      MediaPickGuard(),
      limit: limit,
      videos: videos,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('열면 최근 항목의 첫 쪽을 읽고 첫 장을 크게 보인다', () async {
    final cubit = build();
    await cubit.load();

    expect(cubit.state.status, GalleryStatus.ready);
    expect(cubit.state.album, gallery.recent);
    expect(cubit.state.albums, hasLength(2));
    expect(cubit.state.assets, hasLength(GalleryPickerCubit.pageSize));
    expect(cubit.state.focused, FakeGallery.video);
    expect(cubit.state.selected, isEmpty);
    expect(gallery.lastVideos, isTrue);
  });

  test('권한이 없으면 denied, 설정에서 켜고 돌아오면 다시 묻지 않고 읽는다', () async {
    gallery.access = GalleryAccess.denied;
    final cubit = build();
    await cubit.load();
    expect(cubit.state.status, GalleryStatus.denied);

    gallery.access = GalleryAccess.full;
    await cubit.recheck();
    expect(cubit.state.status, GalleryStatus.ready);
    expect(gallery.asks, 1);
  });

  test('읽지 못하면 failed', () async {
    gallery.fail = true;
    final cubit = build();
    await cubit.load();
    expect(cubit.state.status, GalleryStatus.failed);
  });

  test('이어 읽다가 끝에 닿으면 멈춘다', () async {
    final cubit = build();
    await cubit.load();
    await cubit.loadMore();
    expect(cubit.state.assets, hasLength(101));
    expect(cubit.state.reachedEnd, isTrue);
    await cubit.loadMore();
    expect(cubit.state.assets, hasLength(101));
  });

  test('여러 장: 고른 순서를 지키고, 다시 누르면 빠지고, 한도를 넘으면 false', () async {
    final cubit = build();
    await cubit.load();
    for (final i in [5, 2, 9]) {
      expect(cubit.toggle(FakeGallery.photo(i)), isTrue);
    }
    expect(cubit.toggle(FakeGallery.photo(7)), isFalse);
    expect(cubit.state.selected.map((a) => a.id), ['p5', 'p2', 'p9']);

    expect(cubit.toggle(FakeGallery.photo(9)), isTrue);
    expect(cubit.state.selected.map((a) => a.id), ['p5', 'p2']);
    // 크게 보이는 것은 남은 마지막 것.
    expect(cubit.state.focused, FakeGallery.photo(2));
  });

  test('한 장만: 다른 것을 누르면 바뀐다', () async {
    final cubit = build(limit: 1, videos: false);
    await cubit.load();
    cubit.toggle(FakeGallery.photo(1));
    expect(cubit.toggle(FakeGallery.photo(2)), isTrue);
    expect(cubit.state.selected, [FakeGallery.photo(2)]);
    expect(gallery.lastVideos, isFalse);
  });

  test('앨범을 바꾸면 그 앨범을 보이고, 고른 것은 남는다', () async {
    final cubit = build();
    await cubit.load();
    cubit.toggle(FakeGallery.photo(1));
    await cubit.selectAlbum(FakeGallery.camera);
    expect(cubit.state.album, FakeGallery.camera);
    expect(cubit.state.assets.map((a) => a.id), ['p1000', 'p1001']);
    expect(cubit.state.reachedEnd, isTrue);
    expect(cubit.state.selected, [FakeGallery.photo(1)]);
  });

  test('완료: 원본 경로를 고른 순서로, 사라진 사진은 뺀다', () async {
    gallery.missing.add('p2');
    final cubit = build();
    await cubit.load();
    cubit
      ..toggle(FakeGallery.photo(2))
      ..toggle(FakeGallery.video)
      ..toggle(FakeGallery.photo(4));
    expect(await cubit.confirm(), [
      (path: '/cache/v', kind: MediaKind.video),
      (path: '/cache/p4', kind: MediaKind.photo),
    ]);
    expect(cubit.state.confirming, isFalse);
  });
}
