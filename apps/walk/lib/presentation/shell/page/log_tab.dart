import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/view/diary_view_mode.dart';
import '../../../domain/diary/view/diary_view_preferences.dart';
import '../../diary/page/diary_tab.dart';
import '../../diary/widget/diary_view_action.dart';
import '../../lock/cubit/diary_lock_cubit.dart';
import '../../lock/cubit/diary_lock_state.dart';
import '../../map/page/map_tab.dart';
import '../../map/widget/map_menu.dart';
import '../../settings/open_settings.dart';
import '../../walk/page/walk_home_page.dart';
import '../widget/feature_menu.dart';
import '../widget/top_tabs.dart';
import 'tools_tab.dart';

/// 기록 탭의 상단 탭. 순서가 [TopTabs] 순서다.
enum LogSection { diary, map, walk }

/// 기록 탭 — 지나온 하루를 앱바 제목 자리의 상단 탭([TopTabs])으로 묶는다: 내 일상 기록(일기) · 다닌 곳(지도) · 걸음(걷기).
///
/// 상단 탭은 눌러서만 바꾼다(밀기 없음 — 지도는 끌어 움직인다).
///
/// 앱바는 하나라 actions 와 ⋮ 가 [section] 에 따라 바뀐다 — 일기면 보기([DiaryViewAction]) · 🔍([DiarySearchAction]) 와
/// [DiaryMenu], 지도면 [MapMenu]. 둘 다 일기 잠금 아래라 잠긴 동안은 🔍 없이 앱 설정만 둔다.
/// 걷기는 일기 잠금 밖이다 — 잠겨 있어도 보이고, 🔍 없이 ⋮ 에 걷기 설정.
/// 고른 상단 탭은 셸이 쥐고([section]) 사용자가 바꾸면 [onSectionChanged] 로 알린다. 셸이 바꾸면
/// (스토리 뷰어의 "지도로 보기") 그쪽으로 넘어간다.
///
/// 셸의 `DiaryLockCubit` · 설정 cubit([openSettings]) · 지도 cubit 둘 아래에 둔다.
class LogTab extends StatefulWidget {
  const LogTab({
    required this.selected,
    required this.covered,
    required this.section,
    required this.onSectionChanged,
    super.key,
  });

  /// 하단 탭이 기록인지 — 위에 얹힌 라우트와 무관하다. 일기 · 지도는 이것으로 다시 잠길 때 자기
  /// 팝업(새 스토리 · 스토리 고르기 · ⋮)을 닫을지 정한다. 팝업도 셸에는 얹힌 라우트다.
  final bool selected;

  /// 셸 위에 다른 라우트(설정 · 편집 · 시트 등)가 얹혀 있는지. 걷기만 본다 — 가려진 동안은 목표
  /// 달성을 판정하지 않는다([WalkHomePage.active]). 일기 · 지도는 [selected] 만 본다.
  final bool covered;

  /// 고른 상단 탭. 셸이 소유한다.
  final LogSection section;
  final ValueChanged<LogSection> onSectionChanged;

  @override
  State<LogTab> createState() => _LogTabState();
}

class _LogTabState extends State<LogTab> with SingleTickerProviderStateMixin {
  late final _controller = TabController(
    length: LogSection.values.length,
    initialIndex: widget.section.index,
    vsync: this,
  )..addListener(_onTabChanged);

  DiaryViewPreferences? get _viewPrefs =>
      getIt.isRegistered<DiaryViewPreferences>()
      ? getIt<DiaryViewPreferences>()
      : null;

  /// 일기 보기(피드 · 달력 · 폴더). 마지막에 고른 것으로 시작한다.
  late DiaryViewMode _diaryView = _viewPrefs?.mode ?? DiaryViewMode.feed;

  void _setDiaryView(DiaryViewMode mode) {
    setState(() => _diaryView = mode);
    unawaited(_viewPrefs?.setMode(mode));
  }

  /// 사용자가 상단 탭을 눌렀다. 셸이 바꾼 것([didUpdateWidget])이면 이미 같다.
  void _onTabChanged() {
    final index = _controller.index;
    if (index != widget.section.index) {
      widget.onSectionChanged(LogSection.values[index]);
    }
  }

  @override
  void didUpdateWidget(LogTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.index != widget.section.index) {
      _controller.animateTo(widget.section.index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unlocked = context.select<DiaryLockCubit, bool>(
      (c) => c.state is LockUnlocked,
    );
    return Scaffold(
      appBar: AppBar(
        // 제목은 두지 않는다 — 하단 탭이 '기록' 을 말한다. 그 자리에 상단 탭.
        titleSpacing: AppSpacing.sm,
        title: TopTabs(
          controller: _controller,
          labels: [
            l10n.walkShellTabDiary,
            l10n.walkLogTabMap,
            l10n.walkLogTabWalk,
          ],
        ),
        actions: switch (widget.section) {
          LogSection.diary => [
            if (unlocked) ...[
              DiaryViewAction(mode: _diaryView, onChanged: _setDiaryView),
              const DiarySearchAction(),
            ],
            DiaryMenu(unlocked: unlocked),
          ],
          LogSection.map => [MapMenu(unlocked: unlocked)],
          LogSection.walk => const [FeatureMenu(settings: SettingsTarget.walk)],
        },
      ),
      body: TabBarView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          TabKeepAlive(
            child: DiaryTab(
              active: widget.selected && widget.section == LogSection.diary,
              viewMode: _diaryView,
            ),
          ),
          TabKeepAlive(
            child: MapTab(
              active: widget.selected && widget.section == LogSection.map,
            ),
          ),
          TabKeepAlive(
            child: WalkHomePage(
              active:
                  widget.selected &&
                  !widget.covered &&
                  widget.section == LogSection.walk,
            ),
          ),
        ],
      ),
    );
  }
}
