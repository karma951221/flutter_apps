import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/media/modak_image_picker.dart';
import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/common/entity/image_draft.dart';
import '../../../domain/profile/entity/profile_draft.dart';
import '../../../domain/profile/policy/profile_input_policy.dart';
import 'profile_form_state.dart';

/// 시작하기 · 프로필 고치기 — 관심사 목록과 내 정보를 읽고, [ProfileInputPolicy] 로 먼저
/// 확인한 뒤 저장한다. 프로필 사진은 고르거나 지우는 즉시 따로 저장한다.
@injectable
class ProfileFormCubit extends Cubit<ProfileFormState> {
  ProfileFormCubit(this._auth, this._picker) : super(const ProfileFormState());

  final AuthUseCase _auth;
  final ModakImagePicker _picker;

  Future<void> load() async {
    emit(state.copyWith(status: ProfileFormStatus.loading, failure: null));
    final (interests, profile) = await (
      _auth.interests(),
      _auth.fetchMyProfile(),
    ).wait;
    if (isClosed) return;
    switch ((interests, profile)) {
      case (Ok(value: final list), Ok(value: final mine)):
        emit(
          ProfileFormState(
            status: ProfileFormStatus.editing,
            interests: list,
            profile: mine,
            avatarUrl: mine?.avatarUrl,
            // 목록에서 사라진 관심사는 고른 칸에 남기지 않는다.
            selected: {
              for (final slug in mine?.interests ?? const <String>[])
                if (list.any((i) => i.slug == slug)) slug,
            },
          ),
        );
      case (Err(:final failure), _) || (_, Err(:final failure)):
        emit(
          state.copyWith(
            status: ProfileFormStatus.loadFailed,
            failure: failure,
          ),
        );
    }
  }

  void toggleInterest(String slug) {
    if (state.status != ProfileFormStatus.editing) return;
    final next = {...state.selected};
    if (!next.remove(slug)) {
      if (next.length >= ProfileInputPolicy.interestsMax) return;
      next.add(slug);
    }
    emit(state.copyWith(selected: next, failure: null));
  }

  /// 앨범에서 골라 바로 올리고 저장한다. 닫으면 그대로.
  Future<void> pickAvatar() async {
    if (!_canChangeAvatar) return;
    emit(state.copyWith(avatarBusy: true, failure: null));
    switch (await _picker.pickFromGallery(ImageBudget.avatar)) {
      case Ok(value: final image?):
        await _changeAvatar(image);
      case Ok():
        if (!isClosed) emit(state.copyWith(avatarBusy: false));
      case Err(:final failure):
        if (!isClosed) {
          emit(state.copyWith(avatarBusy: false, failure: failure));
        }
    }
  }

  /// 프로필 사진 지우기(바로 저장).
  Future<void> removeAvatar() async {
    if (!_canChangeAvatar || state.avatarUrl == null) return;
    emit(state.copyWith(avatarBusy: true, failure: null));
    await _changeAvatar(null);
  }

  bool get _canChangeAvatar =>
      state.status == ProfileFormStatus.editing && !state.avatarBusy;

  Future<void> _changeAvatar(ImageDraft? image) async {
    final result = await _auth.changeAvatar(
      currentUrl: state.avatarUrl,
      image: image,
    );
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(avatarUrl: value, avatarBusy: false),
      Err(:final failure) => state.copyWith(
        avatarBusy: false,
        failure: failure,
      ),
    });
  }

  void setAgeConfirmed(bool value) {
    if (state.status != ProfileFormStatus.editing) return;
    emit(state.copyWith(ageConfirmed: value));
  }

  /// 입력을 고치면 지난 저장 실패를 지운다.
  void clearFailure() {
    if (state.failure != null && state.status == ProfileFormStatus.editing) {
      emit(state.copyWith(failure: null));
    }
  }

  Future<void> save({required String region, required String bio}) async {
    if (!state.canSave) return;
    final draft = ProfileDraft(
      region: region,
      bio: bio,
      interests: state.selected.toList(),
      ageConfirmed: state.ageAlreadyConfirmed || state.ageConfirmed,
    );
    final checked = ProfileInputPolicy.normalize(draft);
    if (checked case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
      return;
    }
    emit(state.copyWith(status: ProfileFormStatus.saving, failure: null));
    final result = await _auth.saveProfile(draft);
    if (isClosed) return;
    emit(switch (result) {
      Ok() => state.copyWith(status: ProfileFormStatus.saved),
      Err(:final failure) => state.copyWith(
        status: ProfileFormStatus.editing,
        failure: failure,
      ),
    });
  }
}
