// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:core/core.dart' as _i494;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

import '../../data/auth/supabase_auth_gateway.dart' as _i210;
import '../../data/auth/supabase_auth_repository.dart' as _i526;
import '../../data/chat/supabase_chat_gateway.dart' as _i550;
import '../../data/chat/supabase_chat_repository.dart' as _i245;
import '../../data/event/supabase_event_gateway.dart' as _i803;
import '../../data/event/supabase_event_repository.dart' as _i481;
import '../../data/group/supabase_group_gateway.dart' as _i934;
import '../../data/group/supabase_group_repository.dart' as _i320;
import '../../data/profile/supabase_profile_gateway.dart' as _i423;
import '../../data/profile/supabase_profile_repository.dart' as _i590;
import '../../data/safety/supabase_safety_gateway.dart' as _i224;
import '../../data/safety/supabase_safety_repository.dart' as _i373;
import '../../domain/auth/repository/auth_repository.dart' as _i638;
import '../../domain/auth/usecase/auth_use_case.dart' as _i419;
import '../../domain/chat/repository/chat_repository.dart' as _i272;
import '../../domain/chat/usecase/chat_use_case.dart' as _i659;
import '../../domain/event/repository/event_repository.dart' as _i648;
import '../../domain/event/usecase/event_use_case.dart' as _i7;
import '../../domain/group/repository/group_repository.dart' as _i657;
import '../../domain/group/usecase/group_use_case.dart' as _i367;
import '../../domain/profile/repository/profile_repository.dart' as _i728;
import '../../domain/safety/entity/report_target.dart' as _i28;
import '../../domain/safety/repository/safety_repository.dart' as _i166;
import '../../domain/safety/usecase/safety_use_case.dart' as _i494;
import '../../presentation/auth/cubit/auth_form_cubit.dart' as _i142;
import '../../presentation/auth/cubit/profile_form_cubit.dart' as _i833;
import '../../presentation/chat/cubit/chat_cubit.dart' as _i207;
import '../../presentation/event/cubit/event_detail_cubit.dart' as _i375;
import '../../presentation/event/cubit/event_form_cubit.dart' as _i97;
import '../../presentation/explore/cubit/explore_cubit.dart' as _i332;
import '../../presentation/group/cubit/group_detail_cubit.dart' as _i138;
import '../../presentation/group/cubit/group_edit_cubit.dart' as _i417;
import '../../presentation/group/cubit/group_members_cubit.dart' as _i357;
import '../../presentation/home/cubit/home_cubit.dart' as _i288;
import '../../presentation/profile/cubit/blocked_users_cubit.dart' as _i641;
import '../../presentation/profile/cubit/user_profile_cubit.dart' as _i770;
import '../../presentation/safety/cubit/report_cubit.dart' as _i1048;
import '../../presentation/session/cubit/session_cubit.dart' as _i606;
import '../media/modak_image_picker.dart' as _i603;
import '../splash/splash_seen_store.dart' as _i337;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    await _i494.CorePackageModule().init(gh);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i603.ModakImagePicker>(
      () => _i603.GalleryImagePicker(gh<_i494.ImagePickerService>()),
    );
    gh.lazySingleton<_i337.SplashSeenStore>(
      () => _i337.SecureSplashSeenStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i210.SupabaseAuthGateway>(
      () => registerModule.authGateway(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i423.SupabaseProfileGateway>(
      () => registerModule.profileGateway(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i934.SupabaseGroupGateway>(
      () => registerModule.groupGateway(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i550.SupabaseChatGateway>(
      () => registerModule.chatGateway(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i803.SupabaseEventGateway>(
      () => registerModule.eventGateway(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i224.SupabaseSafetyGateway>(
      () => registerModule.safetyGateway(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i728.ProfileRepository>(
      () => _i590.SupabaseProfileRepository(gh<_i423.SupabaseProfileGateway>()),
    );
    gh.lazySingleton<_i638.AuthRepository>(
      () => _i526.SupabaseAuthRepository(gh<_i210.SupabaseAuthGateway>()),
    );
    gh.lazySingleton<_i419.AuthUseCase>(
      () => _i419.DefaultAuthUseCase(
        gh<_i638.AuthRepository>(),
        gh<_i728.ProfileRepository>(),
      ),
    );
    gh.lazySingleton<_i166.SafetyRepository>(
      () => _i373.SupabaseSafetyRepository(gh<_i224.SupabaseSafetyGateway>()),
    );
    gh.lazySingleton<_i272.ChatRepository>(
      () => _i245.SupabaseChatRepository(gh<_i550.SupabaseChatGateway>()),
    );
    gh.lazySingleton<_i648.EventRepository>(
      () => _i481.SupabaseEventRepository(
        gh<_i803.SupabaseEventGateway>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i657.GroupRepository>(
      () => _i320.SupabaseGroupRepository(gh<_i934.SupabaseGroupGateway>()),
    );
    gh.factory<_i142.AuthFormCubit>(
      () => _i142.AuthFormCubit(gh<_i419.AuthUseCase>()),
    );
    gh.lazySingleton<_i606.SessionCubit>(
      () => _i606.SessionCubit(gh<_i419.AuthUseCase>()),
    );
    gh.lazySingleton<_i494.SafetyUseCase>(
      () => _i494.DefaultSafetyUseCase(gh<_i166.SafetyRepository>()),
    );
    gh.factory<_i641.BlockedUsersCubit>(
      () => _i641.BlockedUsersCubit(
        gh<_i494.SafetyUseCase>(),
        gh<_i419.AuthUseCase>(),
      ),
    );
    gh.lazySingleton<_i367.GroupUseCase>(
      () => _i367.DefaultGroupUseCase(gh<_i657.GroupRepository>()),
    );
    gh.factory<_i833.ProfileFormCubit>(
      () => _i833.ProfileFormCubit(
        gh<_i419.AuthUseCase>(),
        gh<_i603.ModakImagePicker>(),
      ),
    );
    gh.factoryParam<_i1048.ReportCubit, _i28.ReportTarget, dynamic>(
      (target, _) => _i1048.ReportCubit(gh<_i494.SafetyUseCase>(), target),
    );
    gh.lazySingleton<_i659.ChatUseCase>(
      () => _i659.DefaultChatUseCase(gh<_i272.ChatRepository>()),
    );
    gh.lazySingleton<_i7.EventUseCase>(
      () => _i7.DefaultEventUseCase(
        gh<_i648.EventRepository>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.factory<_i357.GroupMembersCubit>(
      () => _i357.GroupMembersCubit(
        gh<_i367.GroupUseCase>(),
        gh<_i494.SafetyUseCase>(),
        gh<_i419.AuthUseCase>(),
      ),
    );
    gh.factoryParam<_i97.EventFormCubit, String, dynamic>(
      (groupId, _) => _i97.EventFormCubit(
        gh<_i7.EventUseCase>(),
        gh<_i494.Clock>(),
        groupId,
      ),
    );
    gh.factory<_i770.UserProfileCubit>(
      () => _i770.UserProfileCubit(
        gh<_i419.AuthUseCase>(),
        gh<_i494.SafetyUseCase>(),
      ),
    );
    gh.factoryParam<_i375.EventDetailCubit, String, dynamic>(
      (eventId, _) => _i375.EventDetailCubit(
        gh<_i7.EventUseCase>(),
        gh<_i367.GroupUseCase>(),
        gh<_i419.AuthUseCase>(),
        gh<_i494.Clock>(),
        eventId,
      ),
    );
    gh.factory<_i288.HomeCubit>(
      () => _i288.HomeCubit(gh<_i367.GroupUseCase>(), gh<_i7.EventUseCase>()),
    );
    gh.factory<_i417.GroupEditCubit>(
      () => _i417.GroupEditCubit(
        gh<_i367.GroupUseCase>(),
        gh<_i419.AuthUseCase>(),
        gh<_i603.ModakImagePicker>(),
      ),
    );
    gh.factory<_i138.GroupDetailCubit>(
      () => _i138.GroupDetailCubit(
        gh<_i367.GroupUseCase>(),
        gh<_i7.EventUseCase>(),
        gh<_i419.AuthUseCase>(),
      ),
    );
    gh.factoryParam<_i207.ChatCubit, String, dynamic>(
      (groupId, _) => _i207.ChatCubit(
        gh<_i659.ChatUseCase>(),
        gh<_i367.GroupUseCase>(),
        gh<_i494.SafetyUseCase>(),
        groupId,
      ),
    );
    gh.factory<_i332.ExploreCubit>(
      () =>
          _i332.ExploreCubit(gh<_i367.GroupUseCase>(), gh<_i419.AuthUseCase>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
