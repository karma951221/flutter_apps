import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../alarm/page/alarm_list_page.dart';
import '../../gift/home/page/give_and_take_page.dart';
import '../../gift/home/widget/gift_menu.dart';
import '../../schedule/page/categories_page.dart';
import '../../schedule/page/schedule_page.dart';
import '../../schedule/page/schedule_search_page.dart';
import '../../schedule/page/schedule_trash_page.dart';
import '../../settings/open_settings.dart';
import '../../translate/page/translate_page.dart';
import '../../translate/page/translate_search_page.dart';
import '../../translate/widget/translate_settings_sheet.dart';
import '../../weather/page/weather_page.dart';
import '../widget/feature_menu.dart';
import '../widget/top_tabs.dart';

/// 도구 탭의 상단 탭. 순서가 [TopTabs] 순서다.
enum ToolsSection { alarm, schedule, weather, translate, gift }

/// 도구 탭 — 알람 · 일정 · 날씨 · 번역 · 주고받기를 앱바 제목 자리의 상단 탭([TopTabs])으로 묶는다. 앞으로 할 일에 쓰는 것이고,
/// 지나온 하루(일기 · 지도 · 걷기)는 기록 탭(`LogTab`)에 있다.
///
/// 상단 탭은 눌러서만 바꾼다(밀기 없음).
///
/// 앱바는 하나라 actions 와 ⋮ 가 [section] 에 따라 바뀐다 — 모두 [FeatureMenu] 한 모양으로,
/// 알람이면 [AlarmPauseAction] 과 알람 기록 · 알람 설정, 일정이면 🔍 검색과 휴지통 · 분류 관리 · 일정 설정,
/// 날씨는 ⋮ 없음. 고른 상단 탭은 셸이 쥐고([section]) 사용자가
/// 바꾸면 [onSectionChanged] 로 알린다. 셸이 바꾸면(홈 화면 위젯으로 열림) 그쪽으로 넘어간다.
///
/// 셸의 `AlarmListCubit` · 설정 cubit 넷([openSettings]) · 날씨 · 일정 cubit 아래에 둔다.
class ToolsTab extends StatefulWidget {
  const ToolsTab({
    required this.active,
    required this.section,
    required this.onSectionChanged,
    required this.onOpenAlarmSettings,
    super.key,
  });

  /// 셸에서 도구 탭이 보이는지. 셸 위에 다른 라우트가 얹혀 있으면 false 다.
  final bool active;

  /// 고른 상단 탭. 셸이 소유한다.
  final ToolsSection section;
  final ValueChanged<ToolsSection> onSectionChanged;

  /// 알람 권한 경고를 눌렀을 때 — [AlarmListPage.onOpenSettings] 로 넘긴다.
  final VoidCallback onOpenAlarmSettings;

  @override
  State<ToolsTab> createState() => _ToolsTabState();
}

class _ToolsTabState extends State<ToolsTab>
    with SingleTickerProviderStateMixin {
  late final _controller = TabController(
    length: ToolsSection.values.length,
    initialIndex: widget.section.index,
    vsync: this,
  )..addListener(_onTabChanged);

  /// 사용자가 상단 탭을 눌렀다. 셸이 바꾼 것([didUpdateWidget])이면 이미 같다.
  void _onTabChanged() {
    final index = _controller.index;
    if (index != widget.section.index) {
      widget.onSectionChanged(ToolsSection.values[index]);
    }
  }

  @override
  void didUpdateWidget(ToolsTab oldWidget) {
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
    return Scaffold(
      appBar: AppBar(
        // 제목은 두지 않는다 — 하단 탭이 '도구' 를 말한다. 그 자리에 상단 탭.
        titleSpacing: AppSpacing.sm,
        title: TopTabs(
          controller: _controller,
          labels: [
            l10n.walkToolsTabAlarm,
            l10n.walkToolsTabSchedule,
            l10n.walkToolsTabWeather,
            l10n.walkToolsTabTranslate,
            l10n.walkToolsTabGift,
          ],
        ),
        actions: switch (widget.section) {
          ToolsSection.alarm => [
            const AlarmPauseAction(),
            FeatureMenu(
              settings: SettingsTarget.alarm,
              entries: [
                FeatureMenuEntry(
                  key: const Key('menu-alarm-history'),
                  label: l10n.walkAlarmHistory,
                  icon: Icons.history_outlined,
                  onTap: () => openAlarmHistory(context),
                ),
              ],
            ),
          ],
          ToolsSection.schedule => [
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: l10n.walkScheduleSearch,
              onPressed: () => unawaited(ScheduleSearchPage.open(context)),
            ),
            FeatureMenu(
              settings: SettingsTarget.schedule,
              entries: [
                FeatureMenuEntry(
                  key: const Key('menu-schedule-trash'),
                  label: l10n.walkScheduleTrash,
                  icon: Icons.delete_outline,
                  onTap: () => unawaited(ScheduleTrashPage.open(context)),
                ),
                FeatureMenuEntry(
                  key: const Key('menu-schedule-categories'),
                  label: l10n.walkScheduleCategories,
                  icon: Icons.label_outline,
                  onTap: () => unawaited(CategoriesPage.open(context)),
                ),
              ],
            ),
          ],
          // 날씨는 설정할 것이 없다 — 항목이 없는 FeatureMenu 는 ⋮ 를 그리지 않는다.
          ToolsSection.weather => const [FeatureMenu()],
          ToolsSection.translate => [
            IconButton(
              key: const Key('translate-search'),
              icon: const Icon(Icons.search),
              tooltip: l10n.walkTranslateSearch,
              onPressed: () => unawaited(TranslateSearchPage.open(context)),
            ),
            FeatureMenu(
              customSettings: FeatureMenuEntry(
                key: const Key('menu-translate-settings'),
                label: l10n.walkTranslateSettings,
                icon: Icons.settings_outlined,
                onTap: () => unawaited(showTranslateSettingsSheet(context)),
              ),
            ),
          ],
          ToolsSection.gift => const [GiftMenu()],
        },
      ),
      // 밀기로는 넘기지 않는다 — 일정 달력 넘기기처럼 화면 안 가로 동작이 겹친다.
      body: TabBarView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          TabKeepAlive(
            child: AlarmListPage(onOpenSettings: widget.onOpenAlarmSettings),
          ),
          TabKeepAlive(
            child: SchedulePage(
              active: widget.active && widget.section == ToolsSection.schedule,
            ),
          ),
          TabKeepAlive(
            child: WeatherPage(
              active: widget.active && widget.section == ToolsSection.weather,
            ),
          ),
          TabKeepAlive(
            child: TranslatePage(
              active: widget.active && widget.section == ToolsSection.translate,
            ),
          ),
          const TabKeepAlive(child: GiveAndTakePage()),
        ],
      ),
    );
  }
}

/// 상단 탭을 넘겨도 화면 상태(걷기 cubit · 스크롤 · 지도)를 버리지 않는다 — `TabBarView` 는
/// 보이지 않는 페이지를 기본으로 버린다. 도구 · 기록 탭이 함께 쓴다.
class TabKeepAlive extends StatefulWidget {
  const TabKeepAlive({required this.child, super.key});

  final Widget child;

  @override
  State<TabKeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<TabKeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
