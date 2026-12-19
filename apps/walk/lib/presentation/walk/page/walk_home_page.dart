import 'dart:async';
import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/settings/repository/settings_repository.dart';
import '../../../domain/walk/entity/daily_activity.dart';
import '../../../domain/walk/entity/goal_progress.dart';
import '../../../domain/walk/entity/health_access.dart';
import '../../../domain/walk/entity/period_kind.dart';
import '../../../domain/walk/usecase/walk_use_case.dart';
import '../cubit/health_access_cubit.dart';
import '../cubit/health_access_state.dart';
import '../cubit/period_activity_cubit.dart';
import '../cubit/step_goal_cubit.dart';
import '../cubit/today_activity_cubit.dart';
import '../cubit/today_activity_state.dart';
import '../widget/period_section.dart';
import '../widget/today_compact_bar.dart';
import '../widget/today_goal_card.dart';
import '../widget/today_header.dart';
import '../widget/walk_skeleton.dart';

/// 걷기 탭. 시작할 때 접근을 확인하고(권한이 없으면 이번 세션에 한 번
/// 요청 화면이 뜬다), 접근 상태가 granted 가 되는 순간 세 cubit 을 읽고,
/// 백그라운드에서 돌아올 때마다 접근을 다시 확인한 뒤 새로 읽는다
/// (자정을 넘겨 돌아오면 use case 가 새 "오늘"로 계산한다).
class WalkHomePage extends StatefulWidget {
  const WalkHomePage({super.key, this.active = true});

  /// 셸에서 이 화면이 보이는지 — 기록 탭 › 걷기가 골라져 있고 셸 위에 다른 라우트(걷기 설정 등)가
  /// 얹혀 있지 않을 때. 숨은 동안은 달성을 판정하지 않는다 — `IndexedStack` 이 숨은 탭도 살려 두고
  /// 가려진 셸도 살아 있어, 화면 밖에서 축하를 써 버리지 않게 한다.
  final bool active;

  @override
  State<WalkHomePage> createState() => _WalkHomePageState();
}

class _WalkHomePageState extends State<WalkHomePage> {
  final _useCase = getIt<WalkUseCase>();
  late final _access = HealthAccessCubit(_useCase)..check();
  late final _today = TodayActivityCubit(_useCase);
  late final _week = PeriodActivityCubit(_useCase, PeriodKind.week);
  late final _month = PeriodActivityCubit(_useCase, PeriodKind.month);
  late final AppLifecycleListener _lifecycle;
  final _scroll = ScrollController();
  PeriodKind _kind = PeriodKind.week;

  /// 오늘 묶음을 펼친 높이 · 접힌 막대 높이. 실제로 배치해 잰 값이고, 재기 전에는 접지 않는다.
  double? _expandedExtent;
  double? _compactExtent;

  /// 아직 연출하지 않은 축하의 날짜(자정). 판정이 참이면 그날로 두고, 카드가 연출하면 비운다 —
  /// 카드가 다시 만들어져도(재시도 · 스크롤) 되풀이하지 않고, 날이 바뀌면 다시 켤 수 있다.
  DateTime? _celebrateFor;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scroll.dispose();
    _access.close();
    _today.close();
    _week.close();
    _month.close();
    super.dispose();
  }

  Future<void> _onResume() async {
    // 복귀 확인으로 막 granted 가 됐으면 리스너가 이미 _load() 한다 — 두 번 읽지 않는다.
    final wasGranted = _access.state.access == HealthAccess.granted;
    await _access.check();
    if (wasGranted && _access.state.access == HealthAccess.granted) {
      await _refresh();
    }
  }

  void _load() {
    _today.load();
    _week.load();
    _month.load();
  }

  Future<void> _refresh() =>
      Future.wait([_today.refresh(), _week.refresh(), _month.refresh()]);

  /// 오늘 값이나 목표가 바뀔 때마다 본다. 오늘 아직 축하하지 않았으면 연출을 켜고
  /// 같은 프레임에 오늘 날짜를 저장해, 같은 날 다시 열면 연출하지 않는다.
  void _judgeCelebration(DailyActivity activity, int goal) {
    final today = _claimCelebration(activity, goal);
    if (today != null) setState(() => _celebrateFor = today);
  }

  /// 축하할 차례면 오늘 날짜를 저장하고 그 날짜를 돌려준다. 숨은 탭이면 판정하지 않는다 —
  /// 보이게 될 때 [didUpdateWidget] 이 다시 본다.
  DateTime? _claimCelebration(DailyActivity activity, int goal) {
    if (!widget.active) return null;
    final settings = getIt<SettingsRepository>();
    final saved = settings.load();
    final today = DateUtils.dateOnly(activity.date);
    if (!shouldCelebrate(
      steps: activity.steps,
      goal: goal,
      today: today,
      lastCelebratedOn: saved.goalCelebratedOn,
    )) {
      return null;
    }
    // 저장이 실패해도 다음에 열 때 한 번 더 축하할 뿐이라 기다리지 않는다.
    unawaited(settings.save(saved.copyWith(goalCelebratedOn: today)));
    return today;
  }

  @override
  void didUpdateWidget(WalkHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 숨은 동안 달성했거나 걷기 설정에서 목표를 낮췄다면 화면이 다시 보이는 지금 축하한다 —
    // 다른 탭에서 돌아올 때와, 걷기 설정처럼 셸 위에 얹힌 화면이 걷힐 때.
    if (!oldWidget.active && widget.active) {
      if (_today.state case TodayActivityLoaded(:final activity)) {
        final today = _claimCelebration(
          activity,
          context.read<StepGoalCubit>().state,
        );
        // 곧 build 가 뒤따르므로 setState 없이 둔다.
        if (today != null) _celebrateFor = today;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // 앱바는 도구 탭이 그린다.
    return Scaffold(
      // 오늘 값은 대시보드가 그려지기 전에 도착할 수 있어 화면 맨 위에서 듣는다.
      body: BlocListener<TodayActivityCubit, TodayActivityState>(
        bloc: _today,
        listener: (context, state) {
          if (state case TodayActivityLoaded(:final activity)) {
            _judgeCelebration(activity, context.read<StepGoalCubit>().state);
          }
        },
        child: BlocConsumer<HealthAccessCubit, HealthAccessState>(
          bloc: _access,
          listenWhen: (previous, current) =>
              previous.access != HealthAccess.granted &&
              current.access == HealthAccess.granted,
          listener: (_, _) => _load(),
          builder: (context, state) => switch (state.access) {
            null => const AppLoading(),
            HealthAccess.notInstalled => Center(
              child: AppPlaceholder(
                icon: Icons.health_and_safety_outlined,
                message: l10n.walkHealthConnectMissing,
                description: l10n.walkHealthConnectMissingDescription,
                actionLabel: l10n.walkInstall,
                onAction: _access.openInstall,
              ),
            ),
            HealthAccess.updateRequired => Center(
              child: AppPlaceholder(
                icon: Icons.system_update_outlined,
                message: l10n.walkHealthConnectUpdate,
                actionLabel: l10n.walkUpdate,
                onAction: _access.openInstall,
              ),
            ),
            HealthAccess.permissionDenied => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppPlaceholder(
                    icon: Icons.directions_walk_outlined,
                    message: l10n.walkPermissionNeeded,
                    description: l10n.walkPermissionDescription,
                    actionLabel: l10n.walkGrantPermission,
                    onAction: _access.request,
                  ),
                  // Health Connect 는 두 번 거부하면 다이얼로그를 생략한다 — 그때의 출구.
                  if (state.canOpenSettings)
                    AppButton.text(
                      label: l10n.walkOpenSettings,
                      onPressed: _access.openSettings,
                    ),
                ],
              ),
            ),
            HealthAccess.granted => _dashboard(l10n),
          },
        ),
      ),
    );
  }

  /// 권한이 있을 때 — 한 스크롤에 오늘(목표 링 카드)과 기록(주간 · 월간 그래프)을 위아래로 둔다.
  /// 2026-10-21 에 두 탭으로 나눴다가, 하단 탭 › 상단 탭 › 오늘 · 기록 › 주간 · 월간으로 탭이 세 단
  /// 겹친다는 QA 로 다시 합쳤다(2026-12-06 사용자 결정). 두 묶음은 섹션 머리로 나누고, 주간 · 월간은
  /// 기록 머리 오른쪽의 작은 세그먼트로 바꾼다.
  ///
  /// 그래프를 볼 때는 오늘 카드가 자리만 차지한다는 QA(2026-12-16)로, 내리면 오늘 카드가 위에 붙은 채
  /// 한 줄 막대로 접히고(누르면 다시 펼침) 기록 머리는 그 아래에 붙어 주간 · 월간을 언제든 바꾼다.
  /// 탭은 다시 나누지 않는다.
  Widget _dashboard(AppLocalizations l10n) => BlocListener<StepGoalCubit, int>(
    // 목표를 낮춰 새로 달성해도 축하한다.
    listener: (context, goal) {
      if (_today.state case TodayActivityLoaded(:final activity)) {
        _judgeCelebration(activity, goal);
      }
    },
    child: RefreshIndicator(
      onRefresh: _refresh,
      child: NotificationListener<ScrollEndNotification>(
        onNotification: _snapToday,
        child: CustomScrollView(
          controller: _scroll,
          // 내용이 짧아도 당겨서 새로고침할 수 있게.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _todaySliver(l10n),
            // 오늘 막대 아래에 붙는다 — 그래프를 보다가 주간 · 월간을 바꾸려고 다시 올라가지 않게.
            PinnedHeaderSliver(
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: AppSectionHeader(
                  l10n.walkTabHistory,
                  trailing: _PeriodKindSwitch(
                    kind: _kind,
                    onChanged: (kind) => setState(() => _kind = kind),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _inset(_periodSection(context))),
            _bottomFill(),
          ],
        ),
      ),
    ),
  );

  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: child,
  );

  /// 펼친 높이 − 접힌 높이. 다 재기 전이거나 카드가 없으면(불러오는 중 · 실패) 0 — 접지 않는다.
  double get _collapseRange {
    final expanded = _expandedExtent;
    final compact = _compactExtent;
    if (_today.state is! TodayActivityLoaded ||
        expanded == null ||
        compact == null) {
      return 0;
    }
    return math.max(0, expanded - compact);
  }

  /// 오늘 묶음. 값이 있을 때만 접히는 머리로, 불러오는 중 · 실패는 그대로 스크롤되는 상자로 둔다.
  Widget _todaySliver(AppLocalizations l10n) =>
      BlocBuilder<TodayActivityCubit, TodayActivityState>(
        bloc: _today,
        builder: (context, state) => switch (state) {
          TodayActivityLoaded(:final activity) => _collapsibleToday(
            l10n,
            activity,
            context.select((StepGoalCubit c) => c.state),
          ),
          TodayActivityLoading() => _staticToday(
            l10n,
            const WalkSkeleton(height: AppSpacing.xl * 9),
          ),
          TodayActivityFailure() => _staticToday(
            l10n,
            AppPlaceholder(
              icon: Icons.error_outline,
              message: l10n.walkLoadFailed,
              actionLabel: l10n.commonRetry,
              onAction: _today.load,
            ),
          ),
        },
      );

  Widget _staticToday(AppLocalizations l10n, Widget body) => SliverToBoxAdapter(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      // 섹션 머리는 왼쪽, 카드는 목록 폭을 꽉 채운다(ListView 일 때처럼).
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [AppSectionHeader(l10n.walkToday), _inset(body)],
    ),
  );

  Widget _collapsibleToday(
    AppLocalizations l10n,
    DailyActivity activity,
    int goal,
  ) {
    // 재기 전에는 펼친 높이 = 접힌 높이로 두어 접지 않는다. 첫 프레임에 재서 다음 프레임부터 맞는다.
    final expanded = _expandedExtent ?? AppSpacing.xl * 9;
    return SliverPersistentHeader(
      pinned: true,
      delegate: TodayHeaderDelegate(
        expandedExtent: expanded,
        compactExtent: _compactExtent ?? expanded,
        expanded: (context, settled) => Column(
          mainAxisSize: MainAxisSize.min,
          // 섹션 머리는 왼쪽, 카드는 목록 폭을 꽉 채운다(ListView 일 때처럼).
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSectionHeader(l10n.walkToday),
            _inset(
              TodayGoalCard(
                activity: activity,
                goal: goal,
                // 접혀 링이 안 보이는 동안은 미뤘다가 펼치면 연출한다.
                celebrate:
                    settled &&
                    _celebrateFor == DateUtils.dateOnly(activity.date),
                // 연출 중 build 에서 불리므로 setState 없이 비운다 — 다음 build 부터 false.
                onCelebrated: () => _celebrateFor = null,
              ),
            ),
          ],
        ),
        compact: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          child: TodayCompactBar(
            key: const Key('walk-today-compact'),
            activity: activity,
            goal: goal,
            onExpand: _expandToday,
          ),
        ),
        onExpandedExtent: (extent) {
          if (mounted && extent != _expandedExtent) {
            setState(() => _expandedExtent = extent);
          }
        },
        onCompactExtent: (extent) {
          if (mounted && extent != _compactExtent) {
            setState(() => _compactExtent = extent);
          }
        },
      ),
    );
  }

  /// 기록이 짧아도 끝까지 내리면 오늘 카드가 다 접히도록 아래를 채운다 —
  /// 접힌 막대 + 기록 머리 + 기록 + 채움 ≥ 화면 높이. 길면 예전처럼 아래 여백 md 만.
  Widget _bottomFill() => BlocBuilder<TodayActivityCubit, TodayActivityState>(
    bloc: _today,
    builder: (context, _) => SliverLayoutBuilder(
      builder: (context, constraints) {
        final fill =
            constraints.viewportMainAxisExtent -
            constraints.precedingScrollExtent +
            _collapseRange;
        return SliverToBoxAdapter(
          child: SizedBox(height: math.max(AppSpacing.md, fill)),
        );
      },
    ),
  );

  /// 교차 구간 가운데서 멈추면 가까운 끝으로 붙인다.
  bool _snapToday(ScrollEndNotification notification) {
    if (notification.depth != 0) return false;
    final target = TodayHeaderDelegate.snapTarget(
      notification.metrics.pixels,
      _collapseRange,
    );
    if (target != null) scheduleMicrotask(() => _scrollTo(target));
    return false;
  }

  /// 접힌 막대를 누르면 맨 위로 — 카드가 다시 펼쳐진다.
  void _expandToday() => _scrollTo(0);

  void _scrollTo(double offset) {
    if (!mounted || !_scroll.hasClients) return;
    if (!AppMotion.enabled(context)) {
      _scroll.jumpTo(offset);
      return;
    }
    unawaited(
      _scroll.animateTo(
        offset,
        duration: AppMotion.medium,
        curve: AppMotion.standard,
      ),
    );
  }

  Widget _periodSection(BuildContext context) => AnimatedSwitcher(
    duration: !AppMotion.enabled(context) ? Duration.zero : AppMotion.long,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    ),
    child: PeriodSection(
      key: ValueKey(_kind),
      cubit: switch (_kind) {
        PeriodKind.week => _week,
        PeriodKind.month => _month,
      },
    ),
  );
}

/// 기록 머리 오른쪽의 주간 | 월간 전환. 머리 줄에 들어가도록 촘촘하게 그린다.
class _PeriodKindSwitch extends StatelessWidget {
  const _PeriodKindSwitch({required this.kind, required this.onChanged});

  final PeriodKind kind;
  final ValueChanged<PeriodKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<PeriodKind>(
      key: const Key('walk-period-kind'),
      // 머리 줄이라 촘촘하게. 글자를 키웠으면 좌우 여백을 더 줄여 360dp · 1.3배 영어에서도
      // 제목이 잘리지 않게 한다.
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: MediaQuery.textScalerOf(context).scale(1) > 1
                ? AppSpacing.xs
                : AppSpacing.sm,
          ),
        ),
      ),
      segments: [
        ButtonSegment(value: PeriodKind.week, label: Text(l10n.walkTabWeek)),
        ButtonSegment(value: PeriodKind.month, label: Text(l10n.walkTabMonth)),
      ],
      selected: {kind},
      showSelectedIcon: false,
      onSelectionChanged: (selected) => onChanged(selected.first),
    );
  }
}
