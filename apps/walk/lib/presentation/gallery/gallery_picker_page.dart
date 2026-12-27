import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../domain/diary/entity/entry_media.dart';
import '../../domain/gallery/gallery_library.dart';
import '../diary/media_picker.dart';
import '../lock/media_pick_guard.dart';
import 'cubit/gallery_picker_cubit.dart';
import 'cubit/gallery_picker_state.dart';
import 'gallery_thumbnail.dart';

/// 앱 안 앨범에서 최대 [limit] 개를 고른다. 닫으면 빈 목록.
///
/// [system] 은 시스템 고르기 창 — 사진 권한을 주지 않았을 때 대신 쓴다. 다 쓴 결과는
/// `MediaPicker.release` 로 캐시 사본을 지운다.
Future<List<PickedMedia>> pickFromGallery(
  BuildContext context, {
  required int limit,
  required Future<List<PickedMedia>> Function() system,
  bool videos = true,
}) async {
  if (!getIt.isRegistered<GalleryLibrary>()) return system();
  final picked = await Navigator.of(context).push<List<PickedMedia>>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => BlocProvider(
        create: (_) => GalleryPickerCubit(
          getIt<GalleryLibrary>(),
          getIt<MediaPickGuard>(),
          limit: limit,
          videos: videos,
        )..load(),
        child: GalleryPickerPage(system: system),
      ),
    ),
  );
  return picked ?? const [];
}

/// 앨범에서 사진 한 장(프로필 · 번역). 닫으면 null. [system] 은 권한이 없을 때의 시스템 고르기 창.
Future<String?> pickPhotoFromGallery(
  BuildContext context, {
  required Future<String?> Function() system,
}) async {
  final picked = await pickFromGallery(
    context,
    limit: 1,
    videos: false,
    system: () async {
      final path = await system();
      return [if (path != null) (path: path, kind: MediaKind.photo)];
    },
  );
  return picked.firstOrNull?.path;
}

/// 인스타그램식 사진 고르기 — 위에 크게 보기, 아래 3칸 정사각 격자. 제목에서 앨범을 바꾸고
/// 여러 장이면 고른 순서대로 번호를 단다. 크게 보기도 함께 스크롤돼 격자를 넓게 볼 수 있다.
class GalleryPickerPage extends StatefulWidget {
  const GalleryPickerPage({required this.system, super.key});

  final Future<List<PickedMedia>> Function() system;

  @override
  State<GalleryPickerPage> createState() => _GalleryPickerPageState();
}

class _GalleryPickerPageState extends State<GalleryPickerPage> {
  static const _columns = 3;

  /// 끝에서 이만큼 남으면 이어 읽는다.
  static const _loadAhead = 800.0;

  late final _cubit = context.read<GalleryPickerCubit>();
  late final _lifecycle = AppLifecycleListener(onResume: _cubit.recheck);
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < _loadAhead) {
      unawaited(_cubit.loadMore());
    }
  }

  void _toggle(GalleryAsset asset) {
    if (_cubit.toggle(asset)) return;
    AppSnackBar.show(
      context,
      message: AppLocalizations.of(context).walkGalleryLimit(_cubit.limit),
    );
  }

  Future<void> _confirm() async {
    final picked = await _cubit.confirm();
    if (!mounted) return;
    if (picked.isEmpty) {
      AppSnackBar.error(
        context,
        message: AppLocalizations.of(context).walkGalleryOpenFailed,
      );
      return;
    }
    Navigator.of(context).pop(picked);
  }

  Future<void> _useSystem() async {
    try {
      final picked = await widget.system();
      if (picked.isNotEmpty && mounted) Navigator.of(context).pop(picked);
    } on Object {
      if (mounted) {
        AppSnackBar.error(
          context,
          message: AppLocalizations.of(context).walkGalleryOpenFailed,
        );
      }
    }
  }

  Future<void> _chooseAlbum(GalleryPickerState state) async {
    final album = await showAppSheet<GalleryAlbum>(
      context: context,
      builder: (context) => AppSheetScaffold(
        title: AppLocalizations.of(context).walkGalleryAlbums,
        children: [
          for (final album in state.albums)
            AppSelectTile(
              title: Text(_albumName(context, album)),
              subtitle: Text('${album.count}'),
              selected: album == state.album,
              onTap: () => Navigator.of(context).pop(album),
            ),
        ],
      ),
    );
    if (album == null || !mounted) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await _cubit.selectAlbum(album);
  }

  static String _albumName(BuildContext context, GalleryAlbum album) =>
      album.isAll ? AppLocalizations.of(context).walkGalleryRecent : album.name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<GalleryPickerCubit, GalleryPickerState>(
      builder: (context, state) {
        final album = state.album;
        final count = state.selected.length;
        final ready = state.status == GalleryStatus.ready;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.walkGalleryClose,
              onPressed: () => Navigator.of(context).pop(),
            ),
            titleSpacing: 0,
            title: ready && album != null
                ? InkWell(
                    onTap: () => unawaited(_chooseAlbum(state)),
                    borderRadius: AppRadius.smAll,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              _albumName(context, album),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.expand_more),
                        ],
                      ),
                    ),
                  )
                : null,
            actions: [
              if (ready)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: AppButton.primary(
                    compact: true,
                    label: _cubit.limit > 1 && count > 0
                        ? l10n.walkGalleryDoneCount(count)
                        : l10n.walkGalleryDone,
                    isLoading: state.confirming,
                    onPressed: count == 0 || state.confirming
                        ? null
                        : () => unawaited(_confirm()),
                  ),
                ),
            ],
          ),
          body: switch (state.status) {
            GalleryStatus.loading => const AppLoading(delayed: true),
            GalleryStatus.failed => AppPlaceholder(
              icon: Icons.error_outline,
              message: l10n.walkGalleryLoadFailed,
              actionLabel: l10n.walkGalleryUseSystem,
              onAction: () => unawaited(_useSystem()),
            ),
            GalleryStatus.denied => _Denied(
              onSettings: () =>
                  unawaited(getIt<GalleryLibrary>().openSettings()),
              onSystem: () => unawaited(_useSystem()),
            ),
            GalleryStatus.ready => _grid(context, state),
          },
        );
      },
    );
  }

  Widget _grid(BuildContext context, GalleryPickerState state) {
    final l10n = AppLocalizations.of(context);
    final library = getIt<GalleryLibrary>();
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final width = MediaQuery.sizeOf(context).width;
    final focused = state.focused;
    return CustomScrollView(
      controller: _scroll,
      slivers: [
        if (state.limitedAccess)
          SliverToBoxAdapter(
            child: AppBanner(
              message: l10n.walkGalleryLimitedAccess,
              actionLabel: l10n.walkGalleryAllowMore,
              onAction: () => unawaited(_cubit.manageAccess()),
            ),
          ),
        if (state.assets.isEmpty && state.reachedEnd)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppPlaceholder(
              icon: Icons.photo_library_outlined,
              message: l10n.walkGalleryEmpty,
            ),
          )
        else ...[
          if (focused != null)
            SliverToBoxAdapter(
              child: AspectRatio(
                key: const Key('gallery-preview'),
                aspectRatio: 1,
                child: GalleryThumbnail(
                  library: library,
                  asset: focused,
                  size: (width * ratio).round(),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.only(top: _gap),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                mainAxisSpacing: _gap,
                crossAxisSpacing: _gap,
              ),
              itemCount: state.assets.length,
              itemBuilder: (context, i) {
                final asset = state.assets[i];
                final order = state.selected.indexOf(asset);
                return _Tile(
                  key: ValueKey('gallery-${asset.id}'),
                  library: library,
                  asset: asset,
                  size: (width / _columns * ratio).round(),
                  order: order < 0 ? null : order + 1,
                  single: _cubit.limit == 1,
                  onTap: () => _toggle(asset),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  static const _gap = AppSpacing.xs / 2;
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.library,
    required this.asset,
    required this.size,
    required this.order,
    required this.single,
    required this.onTap,
    super.key,
  });

  static const _dim = 0.35;

  final GalleryLibrary library;
  final GalleryAsset asset;
  final int size;

  /// 고른 순서(1부터). 고르지 않았으면 null.
  final int? order;
  final bool single;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final order = this.order;
    final duration = asset.duration;
    return Semantics(
      button: true,
      selected: order != null,
      label: asset.kind == MediaKind.video
          ? l10n.walkGalleryVideo
          : l10n.walkGalleryPhoto,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GalleryThumbnail(library: library, asset: asset, size: size),
            if (order != null)
              ColoredBox(color: colors.scrim.withValues(alpha: _dim)),
            if (order != null)
              Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: Container(
                  width: AppSpacing.lg,
                  height: AppSpacing.lg,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primary,
                  ),
                  child: single
                      ? Icon(
                          Icons.check,
                          size: AppSpacing.md,
                          color: colors.onPrimary,
                        )
                      : Text(
                          '$order',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onPrimary,
                          ),
                        ),
                ),
              ),
            if (duration != null)
              Positioned(
                right: AppSpacing.xs,
                bottom: AppSpacing.xs,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.inverseSurface,
                    borderRadius: AppRadius.smAll,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Text(
                      _clock(duration),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onInverseSurface,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 75초 → `1:15`.
  static String _clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

/// 사진 권한이 없을 때 — 설정에서 켜거나, 권한 없이 시스템 창으로 고른다.
class _Denied extends StatelessWidget {
  const _Denied({required this.onSettings, required this.onSystem});

  final VoidCallback onSettings;
  final VoidCallback onSystem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppPlaceholder(
              icon: Icons.photo_library_outlined,
              message: l10n.walkGalleryDenied,
              description: l10n.walkGalleryDeniedHint,
            ),
            AppButton.primary(
              label: l10n.walkGalleryOpenSettings,
              onPressed: onSettings,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton.text(
              label: l10n.walkGalleryUseSystem,
              onPressed: onSystem,
            ),
          ],
        ),
      ),
    );
  }
}
