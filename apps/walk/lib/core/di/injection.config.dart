// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:io' as _i497;

import 'package:core/core.dart' as _i494;
import 'package:flutter_map/flutter_map.dart' as _i525;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_auth/local_auth.dart' as _i152;
import 'package:location/location.dart' as _i645;
import 'package:permission/permission.dart' as _i1009;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:uuid/uuid.dart' as _i706;

import '../../data/ai_fill/prefs_ai_fill_settings.dart' as _i101;
import '../../data/ai_mode/speech_to_text_input.dart' as _i208;
import '../../data/alarm/alarm_permission_module.dart' as _i343;
import '../../data/alarm/archive/drift_ring_archive.dart' as _i380;
import '../../data/alarm/archive/ring_archive_database.dart' as _i869;
import '../../data/alarm/cached_holiday_calendar.dart' as _i93;
import '../../data/alarm/channel_alarm_sound_source.dart' as _i793;
import '../../data/alarm/channel_device_holiday_source.dart' as _i279;
import '../../data/alarm/channel_next_alarm_widget.dart' as _i132;
import '../../data/alarm/channel_reminder_scheduler.dart' as _i553;
import '../../data/alarm/channel_ring_log_source.dart' as _i879;
import '../../data/alarm/holiday_module.dart' as _i183;
import '../../data/alarm/package_alarm_scheduler.dart' as _i238;
import '../../data/alarm/prefs_alarm_repository.dart' as _i1;
import '../../data/backup/area/alarm_backup_area.dart' as _i713;
import '../../data/backup/area/chat_backup_area.dart' as _i809;
import '../../data/backup/area/diary_backup_area.dart' as _i16;
import '../../data/backup/area/gift_backup_area.dart' as _i907;
import '../../data/backup/area/location_backup_area.dart' as _i764;
import '../../data/backup/area/schedule_backup_area.dart' as _i687;
import '../../data/backup/area/settings_backup_area.dart' as _i830;
import '../../data/backup/area/translate_backup_area.dart' as _i688;
import '../../data/backup/area/wiki_backup_area.dart' as _i905;
import '../../data/backup/channel_backup_files.dart' as _i515;
import '../../data/backup/crypto/sniff_backup_file_probe.dart' as _i784;
import '../../data/backup/prefs_backup_preferences.dart' as _i134;
import '../../data/chat/anthropic_chat_model.dart' as _i645;
import '../../data/chat/attachment/file_attachment_loader.dart' as _i255;
import '../../data/chat/channel_keyboard_insets.dart' as _i952;
import '../../data/chat/channel_secure_window.dart' as _i241;
import '../../data/chat/chat_model_registry.dart' as _i1037;
import '../../data/chat/compressed_chat_image_source.dart' as _i957;
import '../../data/chat/database/chat_database.dart' as _i933;
import '../../data/chat/database/drift_answer_feedback_repository.dart'
    as _i345;
import '../../data/chat/database/drift_chat_history_repository.dart' as _i991;
import '../../data/chat/database/drift_chat_memory_store.dart' as _i8;
import '../../data/chat/database/drift_chat_usage_log.dart' as _i1028;
import '../../data/chat/database/drift_persona_repository.dart' as _i188;
import '../../data/chat/database/drift_wiki_repository.dart' as _i3;
import '../../data/chat/openai_chat_model.dart' as _i442;
import '../../data/chat/openai_image_generator.dart' as _i857;
import '../../data/chat/persona/http_persona_source_fetcher.dart' as _i693;
import '../../data/chat/prefs_chat_history_settings.dart' as _i433;
import '../../data/chat/prefs_chat_memory_settings.dart' as _i708;
import '../../data/chat/prefs_chat_model_catalog.dart' as _i878;
import '../../data/chat/prefs_chat_style_settings.dart' as _i452;
import '../../data/chat/prefs_chat_suggestion_store.dart' as _i510;
import '../../data/chat/prefs_memory_schedule.dart' as _i262;
import '../../data/chat/prefs_persona_settings.dart' as _i776;
import '../../data/chat/secure_chat_settings.dart' as _i1030;
import '../../data/chat/workspace/file_workspace.dart' as _i373;
import '../../data/commute/geocoding_address_search.dart' as _i667;
import '../../data/commute/odsay_route_finder.dart' as _i132;
import '../../data/commute/prefs_place_repository.dart' as _i265;
import '../../data/commute/prefs_route_preference_repository.dart' as _i644;
import '../../data/commute/seoul_subway_arrival_source.dart' as _i960;
import '../../data/diary/database/diary_database.dart' as _i611;
import '../../data/diary/drift_diary_repository.dart' as _i1049;
import '../../data/diary/media/exif_photo_meta_reader.dart' as _i797;
import '../../data/diary/media/file_media_store.dart' as _i928;
import '../../data/diary/media/plugin_media_processor.dart' as _i17;
import '../../data/diary/prefs_diary_preferences.dart' as _i383;
import '../../data/diary/prefs_diary_view_preferences.dart' as _i478;
import '../../data/feed/feed_config.dart' as _i690;
import '../../data/feed/rest_feed_repository.dart' as _i320;
import '../../data/gift/database/gift_database.dart' as _i842;
import '../../data/gift/gift_module.dart' as _i803;
import '../../data/gift/ledger/drift_ledger_repository.dart' as _i542;
import '../../data/gift/ledger/prefs_last_event_type_store.dart' as _i23;
import '../../data/gift/note/drift_note_repository.dart' as _i0;
import '../../data/gift/person/drift_person_repository.dart' as _i553;
import '../../data/gift/person/flutter_contacts_source.dart' as _i951;
import '../../data/gift/record/drift_record_repository.dart' as _i657;
import '../../data/gift/record/drift_record_type_repository.dart' as _i290;
import '../../data/location/background_location_access.dart' as _i159;
import '../../data/location/channel_location_recorder.dart' as _i620;
import '../../data/location/database/location_database.dart' as _i121;
import '../../data/location/drift_location_repository.dart' as _i192;
import '../../data/location/prefs_location_preferences.dart' as _i630;
import '../../data/location/prefs_map_style_preferences.dart' as _i478;
import '../../data/lock/channel_screen_lock_settings.dart' as _i952;
import '../../data/lock/local_auth_device_auth.dart' as _i982;
import '../../data/lock/prefs_lock_repository.dart' as _i691;
import '../../data/period_review/prefs_review_store.dart' as _i115;
import '../../data/profile/prefs_profile_repository.dart' as _i33;
import '../../data/schedule/channel_event_reminder_scheduler.dart' as _i591;
import '../../data/schedule/database/schedule_database.dart' as _i444;
import '../../data/schedule/drift_schedule_repository.dart' as _i777;
import '../../data/schedule/drift_todo_repository.dart' as _i820;
import '../../data/schedule/prefs_schedule_preferences.dart' as _i868;
import '../../data/settings/prefs_settings_repository.dart' as _i724;
import '../../data/shortcut/channel_app_shortcuts.dart' as _i476;
import '../../data/transit/odsay_transit_client.dart' as _i90;
import '../../data/transit/prefs_recent_points.dart' as _i697;
import '../../data/transit/prefs_transit_cache.dart' as _i233;
import '../../data/transit/secure_transit_key_store.dart' as _i258;
import '../../data/translate/database/translate_database.dart' as _i39;
import '../../data/translate/drift_translation_repository.dart' as _i317;
import '../../data/translate/file_translate_photo_store.dart' as _i503;
import '../../data/translate/prefs_translate_settings.dart' as _i920;
import '../../data/walk/health/health_gateway.dart' as _i332;
import '../../data/walk/repository/health_connect_activity_repository.dart'
    as _i1016;
import '../../data/weather/open_meteo_weather_repository.dart' as _i850;
import '../../data/weather/prefs_weather_cache.dart' as _i370;
import '../../data/weather/weather_location_source.dart' as _i1033;
import '../../domain/ai_action/ai_action_changes.dart' as _i471;
import '../../domain/ai_action/ai_actions.dart' as _i286;
import '../../domain/ai_action/ai_screen.dart' as _i354;
import '../../domain/ai_action/app_actions.dart' as _i569;
import '../../domain/ai_action/speech_input.dart' as _i780;
import '../../domain/ai_fill/ai_fill_forms.dart' as _i1056;
import '../../domain/ai_fill/ai_fill_settings.dart' as _i659;
import '../../domain/ai_fill/ai_filler.dart' as _i787;
import '../../domain/alarm/ai_action/alarm_actions.dart' as _i407;
import '../../domain/alarm/ai_fill/alarm_form_tools.dart' as _i198;
import '../../domain/alarm/holiday/device_holiday_source.dart' as _i77;
import '../../domain/alarm/holiday/holiday_calendar.dart' as _i961;
import '../../domain/alarm/holiday/holiday_calendar_access.dart' as _i227;
import '../../domain/alarm/permission/alarm_permissions.dart' as _i933;
import '../../domain/alarm/repository/alarm_repository.dart' as _i296;
import '../../domain/alarm/ring_log/ring_archive.dart' as _i361;
import '../../domain/alarm/ring_log/ring_log_source.dart' as _i353;
import '../../domain/alarm/scheduler/alarm_scheduler.dart' as _i702;
import '../../domain/alarm/scheduler/reminder_scheduler.dart' as _i297;
import '../../domain/alarm/sound/alarm_sound_source.dart' as _i344;
import '../../domain/alarm/usecase/alarm_use_case.dart' as _i873;
import '../../domain/alarm/usecase/ring_archiver.dart' as _i626;
import '../../domain/alarm/widget/next_alarm_widget.dart' as _i920;
import '../../domain/backup/backup_area_source.dart' as _i355;
import '../../domain/backup/backup_file_probe.dart' as _i925;
import '../../domain/backup/backup_files.dart' as _i1041;
import '../../domain/backup/backup_preferences.dart' as _i625;
import '../../domain/backup/backup_service.dart' as _i1000;
import '../../domain/chat/attachment/attachment_loader.dart' as _i695;
import '../../domain/chat/chat_history_settings.dart' as _i31;
import '../../domain/chat/chat_model.dart' as _i1004;
import '../../domain/chat/chat_model_catalog.dart' as _i880;
import '../../domain/chat/chat_settings.dart' as _i111;
import '../../domain/chat/chat_style_settings.dart' as _i367;
import '../../domain/chat/chat_trace.dart' as _i825;
import '../../domain/chat/chat_usage_log.dart' as _i520;
import '../../domain/chat/keyboard_insets.dart' as _i112;
import '../../domain/chat/memory/auto_memory.dart' as _i737;
import '../../domain/chat/memory/chat_memorizer.dart' as _i640;
import '../../domain/chat/memory/chat_memory_settings.dart' as _i69;
import '../../domain/chat/memory/chat_memory_store.dart' as _i46;
import '../../domain/chat/memory/diary_memorizer.dart' as _i913;
import '../../domain/chat/memory/memory_notices.dart' as _i525;
import '../../domain/chat/memory/memory_schedule.dart' as _i1036;
import '../../domain/chat/memory/taste_profiler.dart' as _i983;
import '../../domain/chat/memory/taste_signals.dart' as _i923;
import '../../domain/chat/persona/answer_feedback_repository.dart' as _i561;
import '../../domain/chat/persona/import/persona_importer.dart' as _i684;
import '../../domain/chat/persona/import/persona_source.dart' as _i758;
import '../../domain/chat/persona/persona_learner.dart' as _i433;
import '../../domain/chat/persona/persona_repository.dart' as _i235;
import '../../domain/chat/persona/persona_settings.dart' as _i94;
import '../../domain/chat/persona/persona_source_store.dart' as _i513;
import '../../domain/chat/repository/chat_history_repository.dart' as _i752;
import '../../domain/chat/repository/chat_usage_repository.dart' as _i669;
import '../../domain/chat/repository/wiki_repository.dart' as _i624;
import '../../domain/chat/secure_window.dart' as _i555;
import '../../domain/chat/suggest/chat_suggester.dart' as _i675;
import '../../domain/chat/suggest/chat_suggestion_store.dart' as _i440;
import '../../domain/chat/tool/alarm_tools.dart' as _i553;
import '../../domain/chat/tool/chat_image_source.dart' as _i858;
import '../../domain/chat/tool/chat_search_tools.dart' as _i382;
import '../../domain/chat/tool/event_form_tools.dart' as _i1072;
import '../../domain/chat/tool/image_tools.dart' as _i935;
import '../../domain/chat/tool/life_tools.dart' as _i70;
import '../../domain/chat/tool/location_tools.dart' as _i361;
import '../../domain/chat/tool/todo_form_tools.dart' as _i465;
import '../../domain/chat/tool/weather_tools.dart' as _i313;
import '../../domain/chat/tool/wiki_tools.dart' as _i268;
import '../../domain/chat/tool/workspace_tools.dart' as _i215;
import '../../domain/chat/usecase/chat_history_pruner.dart' as _i539;
import '../../domain/chat/usecase/chat_key_verifier.dart' as _i5;
import '../../domain/chat/usecase/chat_model_choice.dart' as _i317;
import '../../domain/chat/usecase/chat_session.dart' as _i502;
import '../../domain/chat/usecase/open_conversation.dart' as _i306;
import '../../domain/chat/usecase/wiki_distiller.dart' as _i870;
import '../../domain/chat/wiki/wiki_context_policy.dart' as _i795;
import '../../domain/chat/workspace/workspace.dart' as _i1060;
import '../../domain/chat/workspace/workspace_changes.dart' as _i155;
import '../../domain/commute/repository/address_search.dart' as _i63;
import '../../domain/commute/repository/place_repository.dart' as _i142;
import '../../domain/commute/repository/route_finder.dart' as _i488;
import '../../domain/commute/repository/route_preference_repository.dart'
    as _i130;
import '../../domain/commute/repository/subway_arrival_source.dart' as _i960;
import '../../domain/commute/usecase/commute_use_case.dart' as _i453;
import '../../domain/day_recap/day_recapper.dart' as _i61;
import '../../domain/diary/ai_action/ai_diary_access.dart' as _i697;
import '../../domain/diary/ai_action/diary_actions.dart' as _i756;
import '../../domain/diary/ai_fill/diary_form_tools.dart' as _i239;
import '../../domain/diary/classify/story_classifier.dart' as _i470;
import '../../domain/diary/draft/draft_writer.dart' as _i856;
import '../../domain/diary/location/place_source.dart' as _i693;
import '../../domain/diary/media/media_processor.dart' as _i674;
import '../../domain/diary/media/media_store.dart' as _i870;
import '../../domain/diary/media/photo_meta_reader.dart' as _i733;
import '../../domain/diary/repository/diary_preferences.dart' as _i300;
import '../../domain/diary/repository/diary_repository.dart' as _i122;
import '../../domain/diary/usecase/diary_use_case.dart' as _i567;
import '../../domain/diary/view/diary_view_preferences.dart' as _i660;
import '../../domain/feed/ai_action/feed_actions.dart' as _i14;
import '../../domain/feed/feed_repository.dart' as _i540;
import '../../domain/gift/ledger/repository/last_event_type_store.dart'
    as _i1009;
import '../../domain/gift/ledger/repository/ledger_repository.dart' as _i352;
import '../../domain/gift/ledger/usecase/ledger_use_case.dart' as _i754;
import '../../domain/gift/note/repository/note_repository.dart' as _i918;
import '../../domain/gift/note/usecase/note_use_case.dart' as _i711;
import '../../domain/gift/person/repository/contact_source.dart' as _i606;
import '../../domain/gift/person/repository/person_repository.dart' as _i793;
import '../../domain/gift/person/usecase/person_use_case.dart' as _i217;
import '../../domain/gift/record/repository/record_repository.dart' as _i87;
import '../../domain/gift/record/repository/record_type_repository.dart'
    as _i295;
import '../../domain/gift/record/usecase/record_use_case.dart' as _i929;
import '../../domain/life_review/life_ai.dart' as _i396;
import '../../domain/life_review/life_facts_reader.dart' as _i1058;
import '../../domain/location/recorder/location_recorder.dart' as _i993;
import '../../domain/location/repository/location_preferences.dart' as _i279;
import '../../domain/location/repository/location_repository.dart' as _i379;
import '../../domain/location/repository/map_style_preferences.dart' as _i483;
import '../../domain/location/usecase/location_eraser.dart' as _i740;
import '../../domain/location/usecase/location_sync.dart' as _i638;
import '../../domain/location/usecase/stay_namer.dart' as _i673;
import '../../domain/lock/device_auth.dart' as _i439;
import '../../domain/lock/lock_repository.dart' as _i43;
import '../../domain/lock/screen_lock_settings.dart' as _i194;
import '../../domain/period_review/review_store.dart' as _i872;
import '../../domain/period_review/review_writer.dart' as _i854;
import '../../domain/profile/profile_repository.dart' as _i716;
import '../../domain/schedule/ai_action/event_actions.dart' as _i723;
import '../../domain/schedule/ai_action/todo_actions.dart' as _i840;
import '../../domain/schedule/reminder/event_reminder_scheduler.dart' as _i714;
import '../../domain/schedule/reminder/event_reminder_texts.dart' as _i658;
import '../../domain/schedule/repository/schedule_preferences.dart' as _i1013;
import '../../domain/schedule/repository/schedule_repository.dart' as _i384;
import '../../domain/schedule/repository/todo_repository.dart' as _i980;
import '../../domain/schedule/usecase/schedule_use_case.dart' as _i870;
import '../../domain/schedule/usecase/todo_use_case.dart' as _i171;
import '../../domain/settings/repository/settings_repository.dart' as _i91;
import '../../domain/shortcut/app_shortcuts.dart' as _i337;
import '../../domain/transit/repository/recent_points.dart' as _i496;
import '../../domain/transit/repository/station_search.dart' as _i621;
import '../../domain/transit/repository/transit_cache.dart' as _i857;
import '../../domain/transit/repository/transit_key_store.dart' as _i910;
import '../../domain/transit/repository/transit_route_source.dart' as _i859;
import '../../domain/transit/usecase/find_transit_routes.dart' as _i510;
import '../../domain/transit/usecase/search_stations.dart' as _i341;
import '../../domain/transit/usecase/transit_api_key.dart' as _i920;
import '../../domain/transit/usecase/transit_point_suggestions.dart' as _i221;
import '../../domain/transit/usecase/verify_transit_key.dart' as _i1051;
import '../../domain/translate/translate_photo_store.dart' as _i565;
import '../../domain/translate/translate_settings.dart' as _i227;
import '../../domain/translate/translation_repository.dart' as _i730;
import '../../domain/translate/translator.dart' as _i677;
import '../../domain/walk/ai_action/walk_actions.dart' as _i84;
import '../../domain/walk/repository/activity_repository.dart' as _i204;
import '../../domain/walk/usecase/walk_use_case.dart' as _i5;
import '../../domain/weather/repository/weather_repository.dart' as _i903;
import '../../domain/weather/weather_cache.dart' as _i858;
import '../../domain/weather/weather_locator.dart' as _i283;
import '../../presentation/backup/cubit/backup_cubit.dart' as _i221;
import '../../presentation/chat/attachment/chat_file_picker.dart' as _i211;
import '../../presentation/chat/chat_open_requests.dart' as _i452;
import '../../presentation/chat/workspace/workspace_share.dart' as _i835;
import '../../presentation/diary/media_picker.dart' as _i287;
import '../../presentation/lock/media_pick_guard.dart' as _i488;
import '../../presentation/map/cubit/map_style_cubit.dart' as _i58;
import '../../presentation/map/cubit/map_view_cubit.dart' as _i276;
import '../../presentation/map/map_open_requests.dart' as _i98;
import '../../presentation/schedule/cubit/categories_cubit.dart' as _i583;
import '../../presentation/schedule/cubit/event_detail_cubit.dart' as _i265;
import '../../presentation/schedule/cubit/event_editor_cubit.dart' as _i417;
import '../../presentation/schedule/cubit/schedule_cubit.dart' as _i916;
import '../../presentation/schedule/cubit/schedule_trash_cubit.dart' as _i239;
import '../../presentation/schedule/cubit/todo_cubit.dart' as _i672;
import '../../presentation/schedule/format/l10n_event_reminder_texts.dart'
    as _i154;
import '../../presentation/transit/cubit/point_picker_cubit.dart' as _i77;
import '../../presentation/transit/cubit/transit_cubit.dart' as _i245;
import '../../presentation/weather/cubit/weather_cubit.dart' as _i931;
import '../config/commute_api_keys.dart' as _i546;
import '../ring_screen.dart' as _i715;
import 'ai_mode_module.dart' as _i617;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    final alarmPermissionModule = _$AlarmPermissionModule();
    final giftModule = _$GiftModule();
    final holidayModule = _$HolidayModule();
    final transitModule = _$TransitModule();
    final aiModeModule = _$AiModeModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.factory<_i525.TileProvider>(() => registerModule.tileProvider);
    gh.lazySingleton<_i494.Clock>(() => registerModule.clock);
    gh.lazySingleton<_i706.Uuid>(() => registerModule.uuid);
    gh.lazySingleton<_i645.LocationGateway>(
      () => registerModule.locationGateway,
    );
    gh.lazySingleton<_i152.LocalAuthentication>(
      () => registerModule.localAuthentication,
    );
    gh.lazySingleton<_i693.PlaceNamer>(() => registerModule.placeNamer);
    gh.lazySingleton<_i519.Client>(() => registerModule.httpClient);
    gh.lazySingleton<_i546.CommuteApiKeys>(() => registerModule.commuteApiKeys);
    gh.lazySingleton<_i690.FeedConfig>(() => registerModule.feedConfig);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i825.ChatTrace>(() => registerModule.chatTrace);
    gh.lazySingleton<_i869.RingArchiveDatabase>(
      () => registerModule.ringArchiveDatabase(),
      dispose: _i291.disposeRingArchiveDatabase,
    );
    gh.lazySingleton<_i933.ChatDatabase>(
      () => registerModule.chatDatabase(),
      dispose: _i291.disposeChatDatabase,
    );
    gh.lazySingleton<_i121.LocationDatabase>(
      () => registerModule.locationDatabase(),
      dispose: _i291.disposeLocationDatabase,
    );
    gh.lazySingleton<_i444.ScheduleDatabase>(
      () => registerModule.scheduleDatabase(),
      dispose: _i291.disposeScheduleDatabase,
    );
    gh.lazySingleton<_i39.TranslateDatabase>(
      () => registerModule.translateDatabase(),
      dispose: _i291.disposeTranslateDatabase,
    );
    gh.lazySingleton<_i715.RingScreen>(() => _i715.RingScreen());
    gh.lazySingleton<_i933.AlarmPermissions>(
      () => alarmPermissionModule.alarmPermissions,
    );
    gh.lazySingleton<_i842.GiftDatabase>(
      () => giftModule.giftDatabase(),
      dispose: _i803.disposeGiftDatabase,
    );
    gh.lazySingleton<_i471.AiActionChanges>(() => _i471.AiActionChanges());
    gh.lazySingleton<_i354.AiScreenRequests>(() => _i354.AiScreenRequests());
    gh.lazySingleton<_i198.AlarmFormTools>(() => const _i198.AlarmFormTools());
    gh.lazySingleton<_i525.MemoryNotices>(
      () => _i525.MemoryNotices(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i465.TodoFormTools>(() => const _i465.TodoFormTools());
    gh.lazySingleton<_i306.OpenConversation>(() => _i306.OpenConversation());
    gh.lazySingleton<_i155.WorkspaceChanges>(() => _i155.WorkspaceChanges());
    gh.lazySingleton<_i697.AiDiaryAccess>(() => _i697.AiDiaryAccess());
    gh.lazySingleton<_i452.ChatOpenRequests>(
      () => _i452.ChatOpenRequests(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i488.MediaPickGuard>(() => _i488.MediaPickGuard());
    gh.lazySingleton<_i98.MapOpenRequests>(
      () => _i98.MapOpenRequests(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i925.BackupFileProbe>(() => _i784.SniffBackupFileProbe());
    gh.lazySingleton<_i494.IdGenerator>(
      () => registerModule.idGenerator(gh<_i706.Uuid>()),
    );
    gh.lazySingleton<_i606.ContactSource>(() => _i951.FlutterContactsSource());
    gh.lazySingleton<_i112.KeyboardInsets>(() => _i952.ChannelKeyboardInsets());
    gh.lazySingleton<_i907.GiftBackupArea>(
      () => registerModule.giftBackupArea(gh<_i842.GiftDatabase>()),
    );
    gh.lazySingleton<_i993.LocationRecorder>(
      () => const _i620.ChannelLocationRecorder(),
    );
    gh.lazySingleton<_i555.SecureWindow>(() => _i241.ChannelSecureWindow());
    gh.lazySingleton<_i361.RingArchive>(
      () => _i380.DriftRingArchive(gh<_i869.RingArchiveDatabase>()),
    );
    gh.lazySingleton<_i194.ScreenLockSettings>(
      () => _i952.ChannelScreenLockSettings(),
    );
    gh.lazySingleton<_i730.TranslationRepository>(
      () => _i317.DriftTranslationRepository(gh<_i39.TranslateDatabase>()),
    );
    gh.lazySingleton<_i752.ChatHistoryRepository>(
      () => _i991.DriftChatHistoryRepository(
        gh<_i933.ChatDatabase>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    await gh.factoryAsync<_i497.Directory>(
      () => registerModule.diaryRoot,
      instanceName: 'diaryRoot',
      preResolve: true,
    );
    gh.lazySingleton<_i337.AppShortcuts>(
      () => const _i476.ChannelAppShortcuts(),
    );
    gh.lazySingleton<_i287.MediaPicker>(
      () => _i287.MediaPicker(gh<_i488.MediaPickGuard>()),
    );
    gh.factory<_i211.ChatFilePicker>(
      () => _i211.ChatFilePicker(gh<_i488.MediaPickGuard>()),
    );
    gh.lazySingleton<_i344.AlarmSoundSource>(
      () => _i793.ChannelAlarmSoundSource(),
    );
    gh.lazySingleton<_i297.ReminderScheduler>(
      () => const _i553.ChannelReminderScheduler(),
    );
    gh.lazySingleton<_i733.PhotoMetaReader>(
      () => const _i797.ExifPhotoMetaReader(),
    );
    gh.lazySingleton<_i910.TransitKeyStore>(
      () => _i258.SecureTransitKeyStore(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i695.AttachmentLoader>(
      () => _i255.FileAttachmentLoader(),
    );
    await gh.factoryAsync<_i497.Directory>(
      () => registerModule.appDocs,
      instanceName: 'appDocs',
      preResolve: true,
    );
    gh.lazySingleton<_i702.AlarmScheduler>(() => _i238.PackageAlarmScheduler());
    gh.lazySingleton<_i111.ChatSettings>(
      () => _i1030.SecureChatSettings(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i835.WorkspaceShare>(
      () => _i835.SharePlusWorkspaceShare(gh<_i488.MediaPickGuard>()),
    );
    gh.lazySingleton<_i857.TransitCache>(
      () => _i233.PrefsTransitCache(
        gh<_i460.SharedPreferences>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i1009.PermissionRequester>(
      () => giftModule.contacts,
      instanceName: 'contactsPermission',
    );
    gh.lazySingleton<_i674.MediaProcessor>(() => _i17.PluginMediaProcessor());
    gh.lazySingleton<_i488.RouteFinder>(
      () => _i132.OdsayRouteFinder(
        gh<_i519.Client>(),
        gh<_i546.CommuteApiKeys>(),
      ),
    );
    gh.lazySingleton<_i332.HealthGateway>(() => _i332.HealthPluginGateway());
    gh.lazySingleton<_i1041.BackupFiles>(() => _i515.ChannelBackupFiles());
    gh.lazySingleton<_i159.BackgroundLocationAccess>(
      () => const _i159.PermissionHandlerBackgroundLocationAccess(),
    );
    gh.lazySingleton<_i63.AddressSearch>(
      () => _i667.GeocodingAddressSearch(gh<_i693.PlaceNamer>()),
    );
    gh.lazySingleton<_i780.SpeechInput>(() => _i208.SpeechToTextInput());
    gh.lazySingleton<_i77.DeviceHolidaySource>(
      () => const _i279.ChannelDeviceHolidaySource(),
    );
    gh.lazySingleton<_i93.CachedHolidayCalendar>(
      () => _i93.CachedHolidayCalendar(
        gh<_i460.SharedPreferences>(),
        gh<_i77.DeviceHolidaySource>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i204.ActivityRepository>(
      () => _i1016.HealthConnectActivityRepository(gh<_i332.HealthGateway>()),
    );
    gh.lazySingleton<_i658.EventReminderTexts>(
      () => const _i154.L10nEventReminderTexts(),
    );
    gh.lazySingleton<_i920.NextAlarmWidget>(
      () => const _i132.ChannelNextAlarmWidget(),
    );
    gh.lazySingleton<_i353.RingLogSource>(
      () => const _i879.ChannelRingLogSource(),
    );
    await gh.factoryAsync<_i497.Directory>(
      () => registerModule.appCache,
      instanceName: 'appCache',
      preResolve: true,
    );
    gh.lazySingleton<_i91.SettingsRepository>(
      () => _i724.PrefsSettingsRepository(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i645.AnthropicChatModel>(
      () => _i645.AnthropicChatModel(gh<_i519.Client>(), gh<_i825.ChatTrace>()),
    );
    gh.lazySingleton<_i442.OpenAiChatModel>(
      () => _i442.OpenAiChatModel(gh<_i519.Client>(), gh<_i825.ChatTrace>()),
    );
    gh.lazySingleton<_i352.LedgerRepository>(
      () => _i542.DriftLedgerRepository(
        gh<_i842.GiftDatabase>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i935.ImageGenerator>(
      () => _i857.OpenAiImageGenerator(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i227.TranslateSettings>(
      () => _i920.PrefsTranslateSettings(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i920.TransitApiKey>(
      () => registerModule.transitApiKey(
        gh<_i910.TransitKeyStore>(),
        gh<_i546.CommuteApiKeys>(),
      ),
    );
    gh.lazySingleton<_i1009.LastEventTypeStore>(
      () => _i23.PrefsLastEventTypeStore(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i872.ReviewStore>(
      () => _i115.PrefsReviewStore(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i87.RecordRepository>(
      () => _i657.DriftRecordRepository(gh<_i842.GiftDatabase>()),
    );
    gh.lazySingleton<_i1004.ChatModelRegistry>(
      () => _i1037.VendorChatModelRegistry(
        gh<_i645.AnthropicChatModel>(),
        gh<_i442.OpenAiChatModel>(),
      ),
    );
    gh.lazySingleton<_i858.WeatherCache>(
      () => _i370.PrefsWeatherCache(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i43.LockRepository>(
      () => _i691.PrefsLockRepository(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i497.Directory>(
      () => registerModule.alarmSoundsRoot(
        gh<_i497.Directory>(instanceName: 'appDocs'),
      ),
      instanceName: 'alarmSoundsRoot',
    );
    gh.lazySingleton<_i440.ChatSuggestionStore>(
      () => _i510.PrefsChatSuggestionStore(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i754.LedgerUseCase>(
      () => _i754.LedgerUseCase(
        gh<_i352.LedgerRepository>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i300.DiaryPreferences>(
      () => _i383.PrefsDiaryPreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i918.NoteRepository>(
      () => _i0.DriftNoteRepository(gh<_i842.GiftDatabase>()),
    );
    gh.lazySingleton<_i142.PlaceRepository>(
      () => _i265.PrefsPlaceRepository(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i46.ChatMemoryStore>(
      () => _i8.DriftChatMemoryStore(gh<_i933.ChatDatabase>()),
    );
    gh.lazySingleton<_i645.LocationAccess>(
      () => registerModule.locationAccess(gh<_i645.LocationGateway>()),
    );
    gh.lazySingleton<_i90.OdsayTransitClient>(
      () => _i90.OdsayTransitClient(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i880.ChatModelCatalog>(
      () => _i878.PrefsChatModelCatalog(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i94.PersonaSettings>(
      () => _i776.PrefsPersonaSettings(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i239.DiaryFormTools>(
      () =>
          _i239.DiaryFormTools(gh<_i300.DiaryPreferences>(), gh<_i494.Clock>()),
    );
    gh.lazySingleton<_i693.PlaceSource>(
      () => registerModule.placeSource(
        gh<_i645.LocationAccess>(),
        gh<_i645.LocationGateway>(),
        gh<_i693.PlaceNamer>(),
      ),
    );
    gh.lazySingleton<_i483.MapStylePreferences>(
      () => _i478.PrefsMapStylePreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i688.TranslateBackupArea>(
      () => registerModule.translateBackupArea(
        gh<_i39.TranslateDatabase>(),
        gh<_i460.SharedPreferences>(),
        gh<_i497.Directory>(instanceName: 'appDocs'),
      ),
    );
    gh.lazySingleton<_i660.DiaryViewPreferences>(
      () => _i478.PrefsDiaryViewPreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i625.BackupPreferences>(
      () => _i134.PrefsBackupPreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i379.LocationRepository>(
      () => _i192.DriftLocationRepository(
        gh<_i121.LocationDatabase>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i960.SubwayArrivalSource>(
      () => _i960.SeoulSubwayArrivalSource(
        gh<_i519.Client>(),
        gh<_i546.CommuteApiKeys>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i565.TranslatePhotoStore>(
      () => _i503.FileTranslatePhotoStore(
        gh<_i497.Directory>(instanceName: 'appDocs'),
      ),
    );
    gh.lazySingleton<_i961.HolidayCalendar>(
      () => holidayModule.holidayCalendar(gh<_i93.CachedHolidayCalendar>()),
    );
    gh.lazySingleton<_i961.HolidayRefresher>(
      () => holidayModule.holidayRefresher(gh<_i93.CachedHolidayCalendar>()),
    );
    gh.lazySingleton<_i716.ProfileRepository>(
      () => _i33.PrefsProfileRepository(
        gh<_i460.SharedPreferences>(),
        gh<_i497.Directory>(instanceName: 'appDocs'),
      ),
    );
    gh.lazySingleton<_i540.FeedRepository>(
      () =>
          _i320.RestFeedRepository(gh<_i519.Client>(), gh<_i690.FeedConfig>()),
    );
    gh.lazySingleton<_i903.WeatherRepository>(
      () => _i850.OpenMeteoWeatherRepository(gh<_i519.Client>()),
    );
    gh.lazySingleton<_i497.Directory>(
      () => registerModule.workspaceRoot(
        gh<_i497.Directory>(instanceName: 'appDocs'),
      ),
      instanceName: 'workspaceRoot',
    );
    gh.lazySingleton<_i561.AnswerFeedbackRepository>(
      () => _i345.DriftAnswerFeedbackRepository(gh<_i933.ChatDatabase>()),
    );
    gh.lazySingleton<_i758.PersonaSourceFetcher>(
      () => _i693.HttpPersonaSourceFetcher(gh<_i519.Client>()),
    );
    gh.factory<_i673.StayNamer>(
      () => _i673.StayNamer(
        gh<_i379.LocationRepository>(),
        gh<_i693.PlaceNamer>(),
      ),
    );
    gh.lazySingleton<_i295.RecordTypeRepository>(
      () => _i290.DriftRecordTypeRepository(
        gh<_i842.GiftDatabase>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i980.TodoRepository>(
      () => _i820.DriftTodoRepository(gh<_i444.ScheduleDatabase>()),
      dispose: _i820.disposeTodoRepository,
    );
    gh.lazySingleton<_i1060.Workspace>(
      () => _i373.FileWorkspace.standard(gh<_i494.Clock>()),
    );
    gh.lazySingleton<_i611.DiaryDatabase>(
      () => registerModule.diaryDatabase(gh<_i494.Clock>()),
      dispose: _i291.disposeDiaryDatabase,
    );
    gh.lazySingleton<_i69.ChatMemorySettings>(
      () => _i708.PrefsChatMemorySettings(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i384.ScheduleRepository>(
      () => _i777.DriftScheduleRepository(
        gh<_i444.ScheduleDatabase>(),
        gh<_i494.Clock>(),
      ),
      dispose: _i777.disposeScheduleRepository,
    );
    gh.lazySingleton<_i793.PersonRepository>(
      () => _i553.DriftPersonRepository(gh<_i842.GiftDatabase>()),
    );
    gh.lazySingleton<_i227.HolidayCalendarAccess>(
      () => holidayModule.holidayCalendarAccess(
        gh<_i93.CachedHolidayCalendar>(),
        gh<_i91.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i31.ChatHistorySettings>(
      () => _i433.PrefsChatHistorySettings(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i367.ChatStyleSettings>(
      () => _i452.PrefsChatStyleSettings(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i513.PersonaSourceStore>(
      () => _i345.DriftPersonaSourceStore(gh<_i933.ChatDatabase>()),
    );
    gh.lazySingleton<_i16.DiaryBackupArea>(
      () => registerModule.diaryBackupArea(
        gh<_i611.DiaryDatabase>(),
        gh<_i497.Directory>(instanceName: 'diaryRoot'),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i235.PersonaRepository>(
      () => _i188.DriftPersonaRepository(gh<_i933.ChatDatabase>()),
    );
    gh.lazySingleton<_i130.RoutePreferenceRepository>(
      () => _i644.PrefsRoutePreferenceRepository(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i1036.MemorySchedule>(
      () => _i262.PrefsMemorySchedule(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i714.EventReminderScheduler>(
      () => _i591.ChannelEventReminderScheduler(
        gh<_i494.Clock>(),
        gh<_i658.EventReminderTexts>(),
      ),
    );
    gh.lazySingleton<_i279.LocationPreferences>(
      () => _i630.PrefsLocationPreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i905.WikiBackupArea>(
      () => registerModule.wikiBackupArea(
        gh<_i933.ChatDatabase>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i217.PersonUseCase>(
      () => _i217.PersonUseCase(
        gh<_i793.PersonRepository>(),
        gh<_i606.ContactSource>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i1013.SchedulePreferences>(
      () => _i868.PrefsSchedulePreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i171.TodoUseCase>(
      () => _i171.TodoUseCase(
        gh<_i980.TodoRepository>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i669.ChatUsageRepository>(
      () => _i1028.DriftChatUsageRepository(gh<_i933.ChatDatabase>()),
    );
    gh.lazySingleton<_i659.AiFillSettings>(
      () => _i101.PrefsAiFillSettings(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i711.NoteUseCase>(
      () => _i711.NoteUseCase(
        gh<_i918.NoteRepository>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i296.AlarmRepository>(
      () => _i1.PrefsAlarmRepository(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i496.RecentPoints>(
      () => _i697.PrefsRecentPoints(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i520.ChatUsageLog>(
      () => _i1028.DriftChatUsageLog(gh<_i933.ChatDatabase>()),
    );
    gh.lazySingleton<_i624.WikiRepository>(
      () =>
          _i3.DriftWikiRepository(gh<_i933.ChatDatabase>(), gh<_i494.Clock>()),
    );
    gh.lazySingleton<_i439.DeviceAuth>(
      () => _i982.LocalAuthDeviceAuth(gh<_i152.LocalAuthentication>()),
    );
    gh.lazySingleton<_i870.MediaStore>(
      () => _i928.FileMediaStore(
        gh<_i497.Directory>(instanceName: 'diaryRoot'),
        gh<_i494.IdGenerator>(),
        gh<_i674.MediaProcessor>(),
      ),
    );
    gh.lazySingleton<_i5.WalkUseCase>(
      () => _i5.DefaultWalkUseCase(
        gh<_i204.ActivityRepository>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i859.TransitRouteSource>(
      () => transitModule.transitRouteSource(gh<_i90.OdsayTransitClient>()),
    );
    gh.lazySingleton<_i621.StationSearch>(
      () => transitModule.stationSearch(gh<_i90.OdsayTransitClient>()),
    );
    gh.factory<_i1051.VerifyTransitKey>(
      () => _i1051.VerifyTransitKey(
        gh<_i621.StationSearch>(),
        gh<_i910.TransitKeyStore>(),
      ),
    );
    gh.lazySingleton<_i764.LocationBackupArea>(
      () => registerModule.locationBackupArea(
        gh<_i121.LocationDatabase>(),
        gh<_i993.LocationRecorder>(),
      ),
    );
    gh.lazySingleton<_i84.WalkActions>(
      () => _i84.WalkActions(gh<_i91.SettingsRepository>()),
    );
    gh.lazySingleton<_i453.CommuteUseCase>(
      () => _i453.CommuteUseCase(
        gh<_i142.PlaceRepository>(),
        gh<_i130.RoutePreferenceRepository>(),
        gh<_i488.RouteFinder>(),
        gh<_i960.SubwayArrivalSource>(),
        gh<_i546.CommuteApiKeys>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i677.Translator>(
      () => _i677.Translator(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i227.TranslateSettings>(),
        gh<_i730.TranslationRepository>(),
        gh<_i565.TranslatePhotoStore>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i675.ChatSuggester>(
      () => _i675.ChatSuggester(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i752.ChatHistoryRepository>(),
        gh<_i440.ChatSuggestionStore>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i221.TransitPointSuggestions>(
      () => _i221.TransitPointSuggestions(
        gh<_i142.PlaceRepository>(),
        gh<_i496.RecentPoints>(),
        gh<_i379.LocationRepository>(),
        gh<_i673.StayNamer>(),
        gh<_i993.LocationRecorder>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i569.AppActions>(
      () => _i569.AppActions(
        gh<_i354.AiScreenRequests>(),
        gh<_i91.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i433.PersonaLearner>(
      () => _i433.PersonaLearner(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i752.ChatHistoryRepository>(),
        gh<_i31.ChatHistorySettings>(),
        gh<_i624.WikiRepository>(),
        gh<_i513.PersonaSourceStore>(),
        gh<_i235.PersonaRepository>(),
        gh<_i94.PersonaSettings>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
        style: gh<_i367.ChatStyleSettings>(),
      ),
    );
    gh.lazySingleton<_i5.ChatKeyVerifier>(
      () => _i5.ChatKeyVerifier(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
      ),
    );
    gh.lazySingleton<_i787.AiFiller>(
      () => _i787.AiFiller(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i659.AiFillSettings>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i840.TodoActions>(
      () =>
          _i840.TodoActions(gh<_i171.TodoUseCase>(), gh<_i465.TodoFormTools>()),
    );
    gh.lazySingleton<_i795.WikiContextPolicy>(
      () => _i795.IndexAndReadPolicy(
        gh<_i624.WikiRepository>(),
        gh<_i31.ChatHistorySettings>(),
      ),
    );
    gh.lazySingleton<_i870.ScheduleUseCase>(
      () => _i870.DefaultScheduleUseCase(
        gh<_i384.ScheduleRepository>(),
        gh<_i494.Clock>(),
        gh<_i1013.SchedulePreferences>(),
        gh<_i714.EventReminderScheduler>(),
      ),
      dispose: _i870.disposeScheduleUseCase,
    );
    gh.lazySingleton<_i858.ChatImageSource>(
      () => _i957.CompressedChatImageSource(gh<_i870.MediaStore>()),
    );
    gh.factory<_i417.EventEditorCubit>(
      () => _i417.EventEditorCubit(
        gh<_i870.ScheduleUseCase>(),
        gh<_i1013.SchedulePreferences>(),
        gh<_i494.Clock>(),
        gh<_i494.IdGenerator>(),
        gh<_i933.AlarmPermissions>(),
      ),
    );
    gh.lazySingleton<_i382.ChatSearchTools>(
      () => _i382.ChatSearchTools(gh<_i46.ChatMemoryStore>()),
    );
    gh.lazySingleton<_i809.ChatBackupArea>(
      () => registerModule.chatBackupArea(
        gh<_i933.ChatDatabase>(),
        gh<_i497.Directory>(instanceName: 'workspaceRoot'),
        gh<_i460.SharedPreferences>(),
        gh<_i111.ChatSettings>(),
      ),
    );
    gh.factory<_i638.LocationSync>(
      () => _i638.LocationSync(
        gh<_i993.LocationRecorder>(),
        gh<_i379.LocationRepository>(),
        gh<_i279.LocationPreferences>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i396.LifeAi>(
      () => _i396.LifeAi(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i14.FeedActions>(
      () => _i14.FeedActions(gh<_i540.FeedRepository>()),
    );
    gh.lazySingleton<_i873.AlarmUseCase>(
      () => _i873.DefaultAlarmUseCase(
        gh<_i296.AlarmRepository>(),
        gh<_i702.AlarmScheduler>(),
        gh<_i494.Clock>(),
        gh<_i297.ReminderScheduler>(),
        gh<_i961.HolidayCalendar>(),
        gh<_i91.SettingsRepository>(),
        gh<_i353.RingLogSource>(),
        gh<_i920.NextAlarmWidget>(),
        gh<_i361.RingArchive>(),
      ),
    );
    gh.lazySingleton<_i58.MapStyleCubit>(
      () => _i58.MapStyleCubit(gh<_i483.MapStylePreferences>()),
      dispose: (i) => i.close(),
    );
    gh.lazySingleton<_i215.WorkspaceTools>(
      () => _i215.WorkspaceTools(
        gh<_i1060.Workspace>(),
        gh<_i695.AttachmentLoader>(),
        changes: gh<_i155.WorkspaceChanges>(),
      ),
    );
    gh.lazySingleton<_i830.SettingsBackupArea>(
      () => registerModule.settingsBackupArea(
        gh<_i460.SharedPreferences>(),
        gh<_i716.ProfileRepository>(),
      ),
    );
    gh.lazySingleton<_i122.DiaryRepository>(
      () => _i1049.DriftDiaryRepository(
        gh<_i611.DiaryDatabase>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i713.AlarmBackupArea>(
      () => registerModule.alarmBackupArea(
        gh<_i460.SharedPreferences>(),
        gh<_i869.RingArchiveDatabase>(),
        gh<_i497.Directory>(instanceName: 'alarmSoundsRoot'),
        gh<_i873.AlarmUseCase>(),
        gh<_i933.AlarmPermissions>(),
      ),
    );
    gh.lazySingleton<_i283.WeatherLocator>(
      () => _i1033.WeatherLocationSource(
        gh<_i645.LocationAccess>(),
        gh<_i645.LocationGateway>(),
        gh<_i693.PlaceNamer>(),
      ),
    );
    gh.lazySingleton<_i539.ChatHistoryPruner>(
      () => _i539.ChatHistoryPruner(
        gh<_i752.ChatHistoryRepository>(),
        gh<_i669.ChatUsageRepository>(),
        gh<_i31.ChatHistorySettings>(),
        gh<_i306.OpenConversation>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i626.RingArchiver>(
      () => _i626.RingArchiver(
        gh<_i353.RingLogSource>(),
        gh<_i361.RingArchive>(),
        gh<_i873.AlarmUseCase>(),
      ),
    );
    gh.factory<_i916.ScheduleCubit>(
      () => _i916.ScheduleCubit(
        gh<_i870.ScheduleUseCase>(),
        gh<_i1013.SchedulePreferences>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i583.CategoriesCubit>(
      () => _i583.CategoriesCubit(
        gh<_i870.ScheduleUseCase>(),
        gh<_i494.IdGenerator>(),
      ),
    );
    gh.lazySingleton<_i923.TasteSignals>(
      () => _i923.TasteSignals(
        gh<_i122.DiaryRepository>(),
        gh<_i361.RingArchive>(),
        gh<_i540.FeedRepository>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i684.PersonaImporter>(
      () => _i684.PersonaImporter(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i235.PersonaRepository>(),
        gh<_i94.PersonaSettings>(),
        gh<_i433.PersonaLearner>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i935.ImageTools>(
      () => _i935.ImageTools(
        gh<_i935.ImageGenerator>(),
        gh<_i1060.Workspace>(),
        gh<_i494.Clock>(),
        changes: gh<_i155.WorkspaceChanges>(),
      ),
    );
    gh.lazySingleton<_i553.AlarmTools>(
      () => _i553.AlarmTools(gh<_i873.AlarmUseCase>()),
    );
    gh.lazySingleton<_i929.RecordUseCase>(
      () => _i929.RecordUseCase(
        gh<_i87.RecordRepository>(),
        gh<_i295.RecordTypeRepository>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i567.DiaryUseCase>(
      () => _i567.DiaryUseCase(
        gh<_i122.DiaryRepository>(),
        gh<_i870.MediaStore>(),
        gh<_i693.PlaceSource>(),
        gh<_i300.DiaryPreferences>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i361.LocationTools>(
      () => _i361.LocationTools(
        gh<_i379.LocationRepository>(),
        gh<_i638.LocationSync>(),
        gh<_i993.LocationRecorder>(),
        gh<_i673.StayNamer>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i740.LocationEraser>(
      () => _i740.LocationEraser(
        gh<_i638.LocationSync>(),
        gh<_i379.LocationRepository>(),
        gh<_i993.LocationRecorder>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i687.ScheduleBackupArea>(
      () => registerModule.scheduleBackupArea(
        gh<_i444.ScheduleDatabase>(),
        gh<_i460.SharedPreferences>(),
        gh<_i870.ScheduleUseCase>(),
      ),
    );
    gh.factory<_i510.FindTransitRoutes>(
      () => _i510.FindTransitRoutes(
        gh<_i859.TransitRouteSource>(),
        gh<_i857.TransitCache>(),
        gh<_i920.TransitApiKey>(),
        gh<_i910.TransitKeyStore>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i265.EventDetailCubit>(
      () => _i265.EventDetailCubit(gh<_i870.ScheduleUseCase>()),
    );
    gh.factory<_i341.SearchStations>(
      () => _i341.SearchStations(
        gh<_i621.StationSearch>(),
        gh<_i857.TransitCache>(),
        gh<_i920.TransitApiKey>(),
        gh<_i910.TransitKeyStore>(),
      ),
    );
    gh.factory<_i276.MapViewCubit>(
      () => _i276.MapViewCubit(
        gh<_i379.LocationRepository>(),
        gh<_i122.DiaryRepository>(),
        gh<_i638.LocationSync>(),
        gh<_i673.StayNamer>(),
        gh<_i993.LocationRecorder>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i672.TodoCubit>(
      () => _i672.TodoCubit(
        gh<_i171.TodoUseCase>(),
        gh<_i787.AiFiller>(),
        gh<_i465.TodoFormTools>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i407.AlarmActions>(
      () => _i407.AlarmActions(
        gh<_i873.AlarmUseCase>(),
        gh<_i198.AlarmFormTools>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i1072.EventFormTools>(
      () => _i1072.EventFormTools(
        gh<_i870.ScheduleUseCase>(),
        gh<_i1013.SchedulePreferences>(),
      ),
    );
    gh.lazySingleton<_i856.DraftWriter>(
      () => _i856.DraftWriter(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i858.ChatImageSource>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i931.WeatherCubit>(
      () => _i931.WeatherCubit(
        gh<_i903.WeatherRepository>(),
        gh<_i283.WeatherLocator>(),
        gh<_i858.WeatherCache>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i313.WeatherTools>(
      () => _i313.WeatherTools(
        gh<_i903.WeatherRepository>(),
        gh<_i283.WeatherLocator>(),
        gh<_i858.WeatherCache>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i77.PointPickerCubit>(
      () => _i77.PointPickerCubit(
        gh<_i341.SearchStations>(),
        gh<_i63.AddressSearch>(),
        gh<_i221.TransitPointSuggestions>(),
        gh<_i910.TransitKeyStore>(),
      ),
    );
    gh.lazySingleton<_i317.ChatModelChoice>(
      () => _i317.ChatModelChoice(
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i5.ChatKeyVerifier>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i239.ScheduleTrashCubit>(
      () => _i239.ScheduleTrashCubit(
        gh<_i870.ScheduleUseCase>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<List<_i355.BackupAreaSource>>(
      () => registerModule.backupAreas(
        gh<_i16.DiaryBackupArea>(),
        gh<_i809.ChatBackupArea>(),
        gh<_i905.WikiBackupArea>(),
        gh<_i713.AlarmBackupArea>(),
        gh<_i830.SettingsBackupArea>(),
        gh<_i764.LocationBackupArea>(),
        gh<_i687.ScheduleBackupArea>(),
        gh<_i688.TranslateBackupArea>(),
        gh<_i907.GiftBackupArea>(),
      ),
    );
    gh.lazySingleton<_i70.LifeTools>(
      () => _i70.LifeTools(
        gh<_i122.DiaryRepository>(),
        gh<_i204.ActivityRepository>(),
        gh<_i626.RingArchiver>(),
        gh<_i361.RingArchive>(),
        gh<_i858.ChatImageSource>(),
        gh<_i361.LocationTools>(),
        gh<_i553.AlarmTools>(),
        gh<_i313.WeatherTools>(),
      ),
    );
    gh.lazySingleton<_i756.DiaryActions>(
      () => _i756.DiaryActions(
        gh<_i567.DiaryUseCase>(),
        gh<_i122.DiaryRepository>(),
        gh<_i239.DiaryFormTools>(),
        gh<_i697.AiDiaryAccess>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i268.WikiTools>(
      () => _i268.WikiTools(
        gh<_i624.WikiRepository>(),
        gh<_i122.DiaryRepository>(),
      ),
    );
    gh.lazySingleton<_i723.EventActions>(
      () => _i723.EventActions(
        gh<_i870.ScheduleUseCase>(),
        gh<_i1072.EventFormTools>(),
        gh<_i494.Clock>(),
        gh<_i494.IdGenerator>(),
      ),
    );
    gh.lazySingleton<_i1058.LifeFactsReader>(
      () => _i1058.LifeFactsReader(
        gh<_i361.LocationTools>(),
        gh<_i204.ActivityRepository>(),
        gh<_i626.RingArchiver>(),
        gh<_i361.RingArchive>(),
        gh<_i122.DiaryRepository>(),
        gh<_i91.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i854.ReviewWriter>(
      () => _i854.ReviewWriter(
        gh<_i1058.LifeFactsReader>(),
        gh<_i396.LifeAi>(),
        gh<_i872.ReviewStore>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i470.StoryClassifier>(
      () => _i470.StoryClassifier(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i880.ChatModelCatalog>(),
        gh<_i122.DiaryRepository>(),
        gh<_i300.DiaryPreferences>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i870.WikiDistiller>(
      () => _i870.WikiDistiller(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i111.ChatSettings>(),
        gh<_i317.ChatModelChoice>(),
        gh<_i31.ChatHistorySettings>(),
        gh<_i752.ChatHistoryRepository>(),
        gh<_i624.WikiRepository>(),
        gh<_i268.WikiTools>(),
        gh<_i122.DiaryRepository>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
        catalog: gh<_i880.ChatModelCatalog>(),
      ),
    );
    gh.lazySingleton<_i61.DayRecapper>(
      () => _i61.DayRecapper(
        gh<_i1058.LifeFactsReader>(),
        gh<_i396.LifeAi>(),
        gh<_i300.DiaryPreferences>(),
      ),
    );
    gh.lazySingleton<_i1000.BackupService>(
      () => registerModule.backupService(
        gh<List<_i355.BackupAreaSource>>(),
        gh<_i497.Directory>(instanceName: 'appDocs'),
        gh<_i497.Directory>(instanceName: 'appCache'),
        gh<_i494.Clock>(),
        gh<_i1041.BackupFiles>(),
      ),
    );
    gh.factory<_i245.TransitCubit>(
      () => _i245.TransitCubit(
        gh<_i510.FindTransitRoutes>(),
        gh<_i693.PlaceSource>(),
        gh<_i496.RecentPoints>(),
        gh<_i910.TransitKeyStore>(),
      ),
    );
    gh.lazySingleton<_i286.AiActions>(
      () => _i286.AiActions(
        gh<_i723.EventActions>(),
        gh<_i840.TodoActions>(),
        gh<_i407.AlarmActions>(),
        gh<_i756.DiaryActions>(),
        gh<_i84.WalkActions>(),
        gh<_i14.FeedActions>(),
        gh<_i569.AppActions>(),
      ),
    );
    gh.lazySingleton<_i502.ChatSession>(
      () => _i502.ChatSession(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i70.LifeTools>(),
        gh<_i111.ChatSettings>(),
        gh<_i317.ChatModelChoice>(),
        gh<_i494.Clock>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i825.ChatTrace>(),
        gh<_i795.WikiContextPolicy>(),
        gh<_i268.WikiTools>(),
        gh<_i215.WorkspaceTools>(),
        profile: gh<_i716.ProfileRepository>(),
        style: gh<_i367.ChatStyleSettings>(),
        imageTools: gh<_i935.ImageTools>(),
        memory: gh<_i69.ChatMemorySettings>(),
        chatSearch: gh<_i382.ChatSearchTools>(),
        forms: gh<_i1056.AiFillForms>(),
        actions: gh<_i286.AiActions>(),
        persona: gh<_i235.PersonaRepository>(),
        personaSettings: gh<_i94.PersonaSettings>(),
      ),
    );
    gh.lazySingleton<_i1056.AiFillForms>(
      () => _i1056.AiFillForms(
        gh<_i1072.EventFormTools>(),
        gh<_i465.TodoFormTools>(),
        gh<_i198.AlarmFormTools>(),
        gh<_i239.DiaryFormTools>(),
      ),
    );
    gh.lazySingleton<_i983.TasteProfiler>(
      () => _i983.TasteProfiler(
        gh<_i870.WikiDistiller>(),
        gh<_i624.WikiRepository>(),
        gh<_i111.ChatSettings>(),
        gh<_i69.ChatMemorySettings>(),
        gh<_i1036.MemorySchedule>(),
        gh<_i923.TasteSignals>(),
        gh<_i525.MemoryNotices>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i640.ChatMemorizer>(
      () => _i640.ChatMemorizer(
        gh<_i870.WikiDistiller>(),
        gh<_i46.ChatMemoryStore>(),
        gh<_i752.ChatHistoryRepository>(),
        gh<_i624.WikiRepository>(),
        gh<_i111.ChatSettings>(),
        gh<_i69.ChatMemorySettings>(),
        gh<_i525.MemoryNotices>(),
      ),
    );
    gh.factory<_i221.BackupCubit>(
      () => _i221.BackupCubit(
        gh<_i1000.BackupService>(),
        gh<_i1041.BackupFiles>(),
        gh<_i925.BackupFileProbe>(),
        gh<_i625.BackupPreferences>(),
        gh<_i494.Clock>(),
        gh<_i488.MediaPickGuard>(),
      ),
    );
    gh.lazySingleton<_i913.DiaryMemorizer>(
      () => _i913.DiaryMemorizer(
        gh<_i870.WikiDistiller>(),
        gh<_i122.DiaryRepository>(),
        gh<_i624.WikiRepository>(),
        gh<_i111.ChatSettings>(),
        gh<_i69.ChatMemorySettings>(),
        gh<_i1036.MemorySchedule>(),
        gh<_i525.MemoryNotices>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i737.AutoMemory>(
      () => _i737.AutoMemory(
        gh<_i640.ChatMemorizer>(),
        gh<_i913.DiaryMemorizer>(),
        gh<_i983.TasteProfiler>(),
        gh<_i525.MemoryNotices>(),
        gh<_i111.ChatSettings>(),
      ),
    );
    gh.lazySingleton<_i502.ChatSession>(
      () => aiModeModule.aiModeSession(
        gh<_i1004.ChatModelRegistry>(),
        gh<_i70.LifeTools>(),
        gh<_i111.ChatSettings>(),
        gh<_i317.ChatModelChoice>(),
        gh<_i494.Clock>(),
        gh<_i520.ChatUsageLog>(),
        gh<_i494.IdGenerator>(),
        gh<_i825.ChatTrace>(),
        gh<_i795.WikiContextPolicy>(),
        gh<_i268.WikiTools>(),
        gh<_i215.WorkspaceTools>(),
        gh<_i716.ProfileRepository>(),
        gh<_i367.ChatStyleSettings>(),
        gh<_i1056.AiFillForms>(),
        gh<_i286.AiActions>(),
        gh<_i235.PersonaRepository>(),
        gh<_i94.PersonaSettings>(),
      ),
      instanceName: 'aiModeSession',
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}

class _$AlarmPermissionModule extends _i343.AlarmPermissionModule {}

class _$GiftModule extends _i803.GiftModule {}

class _$HolidayModule extends _i183.HolidayModule {}

class _$TransitModule extends _i90.TransitModule {}

class _$AiModeModule extends _i617.AiModeModule {}
