import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translation.dart';

/// 찍은(또는 고른) 사진 위에서 번역할 영역을 고른다(D1 — 찍고 나서 정지 화면에서 조절).
///
/// 처음엔 거의 전체. 모서리를 끌면 크기, 안쪽을 끌면 자리를 바꾼다. [번역]은 영역(0~1, 화면에 보이는
/// 방향 = EXIF 회전을 굽은 방향)을 돌려주고, 닫으면 null.
class TranslateCropPage extends StatefulWidget {
  const TranslateCropPage({required this.path, super.key});

  final String path;

  static Future<TranslateRect?> open(BuildContext context, String path) =>
      Navigator.of(context).push<TranslateRect>(
        MaterialPageRoute(builder: (_) => TranslateCropPage(path: path)),
      );

  @override
  State<TranslateCropPage> createState() => _TranslateCropPageState();
}

class _TranslateCropPageState extends State<TranslateCropPage> {
  static const _initial = TranslateRect(
    left: 0.05,
    top: 0.05,
    right: 0.95,
    bottom: 0.95,
  );

  late final _image = FileImage(File(widget.path));
  ImageStream? _stream;
  late final _listener = ImageStreamListener(_onImage);
  Size? _size;
  TranslateRect _rect = _initial;

  /// 끄는 중인 것 — 모서리(0 왼위 · 1 오위 · 2 왼아래 · 3 오아래) 또는 -1 안쪽.
  int? _drag;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream?.removeListener(_listener);
    _stream = _image.resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  void _onImage(ImageInfo info, bool _) {
    final size = Size(
      info.image.width.toDouble(),
      info.image.height.toDouble(),
    );
    info.dispose();
    if (mounted) setState(() => _size = size);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  /// 사진이 [box] 안에 contain 으로 놓인 자리.
  static Rect _fit(Size image, Size box) {
    final s = math.min(box.width / image.width, box.height / image.height);
    final w = image.width * s;
    final h = image.height * s;
    return Rect.fromLTWH((box.width - w) / 2, (box.height - h) / 2, w, h);
  }

  Rect _toScreen(Rect frame) => Rect.fromLTRB(
    frame.left + _rect.left * frame.width,
    frame.top + _rect.top * frame.height,
    frame.left + _rect.right * frame.width,
    frame.top + _rect.bottom * frame.height,
  );

  void _start(Offset at, Rect frame) {
    final r = _toScreen(frame);
    final corners = [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight];
    var best = -1;
    var bestDist = _handleReach;
    for (var i = 0; i < corners.length; i++) {
      final d = (corners[i] - at).distance;
      if (d < bestDist) {
        best = i;
        bestDist = d;
      }
    }
    _drag = best >= 0 ? best : (r.contains(at) ? -1 : null);
  }

  void _update(Offset delta, Rect frame) {
    final drag = _drag;
    if (drag == null) return;
    final dx = delta.dx / frame.width;
    final dy = delta.dy / frame.height;
    var r = _rect;
    if (drag == -1) {
      final w = r.right - r.left;
      final h = r.bottom - r.top;
      final l = (r.left + dx).clamp(0.0, 1.0 - w);
      final t = (r.top + dy).clamp(0.0, 1.0 - h);
      r = TranslateRect(left: l, top: t, right: l + w, bottom: t + h);
    } else {
      final left = drag == 0 || drag == 2;
      final top = drag == 0 || drag == 1;
      r = TranslateRect(
        left: left ? (r.left + dx).clamp(0.0, r.right - _minSide) : r.left,
        right: left ? r.right : (r.right + dx).clamp(r.left + _minSide, 1.0),
        top: top ? (r.top + dy).clamp(0.0, r.bottom - _minSide) : r.top,
        bottom: top ? r.bottom : (r.bottom + dy).clamp(r.top + _minSide, 1.0),
      );
    }
    setState(() => _rect = r);
  }

  static const _minSide = 0.08;
  static const _handleReach = 40.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = _size;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.walkTranslateClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l10n.walkTranslateCropTitle),
        actions: [
          AppButton.text(
            key: const Key('translate-crop-go'),
            label: l10n.walkTranslateCropAction,
            compact: true,
            onPressed: size == null
                ? null
                : () => Navigator.of(context).pop(_rect.normalized()),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: size == null
                ? const AppLoading(delayed: true)
                : LayoutBuilder(
                    builder: (context, box) {
                      final frame = _fit(size, box.biggest);
                      return GestureDetector(
                        key: const Key('translate-crop-area'),
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (d) => _start(d.localPosition, frame),
                        onPanUpdate: (d) => _update(d.delta, frame),
                        onPanEnd: (_) => _drag = null,
                        child: Stack(
                          children: [
                            Positioned.fromRect(
                              rect: frame,
                              child: Image(image: _image, fit: BoxFit.fill),
                            ),
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _CropPainter(
                                  frame: frame,
                                  rect: _toScreen(frame),
                                  scrim: Theme.of(context).colorScheme.scrim,
                                  line: Theme.of(context).colorScheme.primary,
                                  handle: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: AppFootnote(
              l10n.walkTranslateCropHint,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

/// 영역 밖을 어둡게, 영역 테두리와 네 모서리 손잡이.
class _CropPainter extends CustomPainter {
  _CropPainter({
    required this.frame,
    required this.rect,
    required this.scrim,
    required this.line,
    required this.handle,
  });

  final Rect frame;
  final Rect rect;
  final Color scrim;
  final Color line;
  final Color handle;

  static const _handleRadius = 9.0;

  @override
  void paint(Canvas canvas, Size size) {
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(frame)
      ..addRect(rect);
    canvas
      ..drawPath(outside, Paint()..color = scrim.withValues(alpha: 0.55))
      ..drawRect(
        rect,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    for (final c in [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ]) {
      canvas
        ..drawCircle(c, _handleRadius, Paint()..color = line)
        ..drawCircle(c, _handleRadius - 3, Paint()..color = handle);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.rect != rect || old.frame != frame || old.line != line;
}
