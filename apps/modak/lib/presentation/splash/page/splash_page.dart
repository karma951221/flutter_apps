import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/splash/splash_seen_store.dart';
import '../../common/failure_message.dart';
import '../../session/cubit/session_cubit.dart';
import '../../session/cubit/session_state.dart';
import '../../theme/modak_theme.dart';
import '../widget/campfire_scene.dart';

/// 스플래시(/splash) — 네이티브 스플래시(불꽃만)를 이어받아 사람이 하나씩 둘러앉는다
/// ([브랜드 §스플래시](../../../../docs/brand.md)).
///
/// 장면이 끝나고 **그리고** 세션 상태를 알게 되면 [onFinished] 를 한 번 부른다 — 첫 화면은
/// 라우터가 세션으로 정한다. 첫 프로필 읽기가 실패하면 다시 시도를 띄운다.
/// 라이트 · 다크와 상관없이 늘 밤 바탕이다.
class SplashPage extends StatefulWidget {
  const SplashPage({required this.onFinished, super.key});

  final VoidCallback onFinished;

  static const title = '모닥';
  static const tagline = '곁에 앉을 자리';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _scene = AnimationController(vsync: this);
  late final AnimationController _flicker = AnimationController(
    vsync: this,
    duration: _flickerPeriod,
  );
  final _store = getIt<SplashSeenStore>();

  static const _flickerPeriod = Duration(milliseconds: 700);

  bool _started = false;
  bool _sceneDone = false;
  bool _finished = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!AppMotion.enabled(context)) {
      // 애니메이션 줄이기 — 완성된 장면을 바로 그린다.
      _scene.value = 1;
      _sceneDone = true;
      _store.markSeen();
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFinish());
      return;
    }
    _flicker.repeat(reverse: true);
    _play();
  }

  Future<void> _play() async {
    final seen = await _store.hasSeen();
    if (!mounted) return;
    _scene.duration = seen
        ? CampfireTimeline.shortDuration
        : CampfireTimeline.fullDuration;
    await _scene.forward().orCancel.catchError((_) {});
    if (!mounted) return;
    _sceneDone = true;
    if (!seen) await _store.markSeen();
    if (!mounted) return;
    _maybeFinish();
  }

  void _maybeFinish() {
    if (!mounted || _finished || !_sceneDone) return;
    final session = context.read<SessionCubit>().state;
    if (session is SessionUnknown || session is SessionLoadFailed) return;
    _finished = true;
    _flicker.stop();
    widget.onFinished();
  }

  @override
  void dispose() {
    _scene.dispose();
    _flicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocListener<SessionCubit, SessionState>(
      listener: (_, _) => _maybeFinish(),
      child: Scaffold(
        backgroundColor: ModakColors.splashBackground,
        body: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_scene, _flicker]),
              builder: (context, _) {
                final textOpacity = CampfireTimeline.text(_scene.value);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: ModakSize.splashScene,
                      child: CustomPaint(
                        key: const Key('splash-scene'),
                        painter: CampfirePainter(
                          progress: _scene.value,
                          flicker: _flicker.value,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Opacity(
                      opacity: textOpacity,
                      child: Column(
                        children: [
                          Text(
                            SplashPage.title,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: ModakColors.person,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            SplashPage.tagline,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: ModakColors.ember,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _Retry(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// 첫 프로필 읽기가 실패했을 때만 보이는 다시 시도.
class _Retry extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionCubit>().state;
    if (state is! SessionLoadFailed) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        children: [
          Text(
            failureMessage(context, state.failure),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: ModakColors.person),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(
            key: const Key('splash-retry'),
            label: '다시 시도',
            compact: true,
            onPressed: context.read<SessionCubit>().refresh,
          ),
        ],
      ),
    );
  }
}
