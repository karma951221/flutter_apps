import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/profile/policy/profile_input_policy.dart';
import '../../common/failure_message.dart';
import '../../common/widget/bottom_action.dart';
import '../../common/widget/interest_chips.dart';
import '../../theme/modak_theme.dart';
import '../cubit/profile_form_cubit.dart';
import '../cubit/profile_form_state.dart';
import '../widget/age_confirm_tile.dart';

/// 시작하기(/onboarding) · 프로필 고치기(/me/edit) — 같은 폼이다(design.md §3).
///
/// 프로필 사진(고르면 바로 저장) · 동네(글자) · 관심사 칩(0~10) · 소개(≤150) · 14세 확인(아직 안
/// 했으면). 저장하면 [onDone].
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    required this.onDone,
    this.isEdit = false,
    this.onSkip,
    this.onSignOut,
    super.key,
  });

  final VoidCallback onDone;

  /// true 면 "프로필 고치기" 제목 · 저장 문구.
  final bool isEdit;

  /// "나중에" — 이미 준비된 사람이 가입 직후 들렀을 때만 넘긴다.
  final VoidCallback? onSkip;

  /// 로그아웃 — 시작하기를 끝내야만 들어갈 수 있는 사람이 빠져나갈 길.
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ProfileFormCubit>()..load(),
    child: _OnboardingView(
      onDone: onDone,
      isEdit: isEdit,
      onSkip: onSkip,
      onSignOut: onSignOut,
    ),
  );
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView({
    required this.onDone,
    required this.isEdit,
    required this.onSkip,
    required this.onSignOut,
  });

  final VoidCallback onDone;
  final bool isEdit;
  final VoidCallback? onSkip;
  final VoidCallback? onSignOut;

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _region = TextEditingController();
  final _bio = TextEditingController();

  @override
  void dispose() {
    _region.dispose();
    _bio.dispose();
    super.dispose();
  }

  static const _fieldErrors = {'bio', 'region'};

  void _onState(BuildContext context, ProfileFormState state) {
    switch (state) {
      case ProfileFormState(status: ProfileFormStatus.saved):
        widget.onDone();
      case ProfileFormState(
            status: ProfileFormStatus.editing,
            failure: final failure?,
          )
          when !_fieldErrors.contains(_fieldOf(failure)):
        showFailureSnackBar(context, failure);
      default:
        break;
    }
  }

  /// 읽기가 끝나면 입력칸에 지금 값을 한 번 채운다.
  void _onLoaded(BuildContext context, ProfileFormState state) {
    _region.text = state.profile?.region ?? '';
    _bio.text = state.profile?.bio ?? '';
  }

  static String? _fieldOf(Failure failure) => switch (failure) {
    ValidationFailure(:final field) => field,
    _ => null,
  };

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<ProfileFormCubit>().save(region: _region.text, bio: _bio.text);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEdit ? '프로필 고치기' : '시작하기';
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileFormCubit, ProfileFormState>(
          listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
          listener: _onState,
        ),
        BlocListener<ProfileFormCubit, ProfileFormState>(
          listenWhen: (a, b) =>
              a.status == ProfileFormStatus.loading &&
              b.status == ProfileFormStatus.editing,
          listener: _onLoaded,
        ),
      ],
      child: BlocBuilder<ProfileFormCubit, ProfileFormState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              if (widget.onSkip case final onSkip?)
                AppButton.text(
                  key: const Key('onboarding-skip'),
                  label: '나중에',
                  compact: true,
                  onPressed: onSkip,
                ),
              if (widget.onSignOut case final onSignOut?)
                AppButton.text(
                  key: const Key('onboarding-sign-out'),
                  label: '로그아웃',
                  compact: true,
                  onPressed: onSignOut,
                ),
            ],
          ),
          body: SafeArea(child: _body(context, state)),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ProfileFormState state) {
    final cubit = context.read<ProfileFormCubit>();
    switch (state.status) {
      case ProfileFormStatus.loading:
        return const AppLoading(delayed: true);
      case ProfileFormStatus.loadFailed:
        return Center(
          child: AppPlaceholder(
            icon: Icons.cloud_off_outlined,
            message: failureMessage(
              context,
              state.failure ?? const Failure.unknown(),
            ),
            actionLabel: '다시 시도',
            onAction: cubit.load,
          ),
        );
      case ProfileFormStatus.editing ||
          ProfileFormStatus.saving ||
          ProfileFormStatus.saved:
        break;
    }
    final busy = state.status != ProfileFormStatus.editing;
    final avatarEnabled = !busy && !state.avatarBusy;
    final failure = state.failure;
    String? errorFor(String field) =>
        failure != null && _fieldOf(failure) == field
        ? failureMessage(context, failure)
        : null;
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              if (!widget.isEdit) ...[
                Text(
                  '곁에 앉을 자리를 찾을 수 있게 조금만 알려 주세요',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Row(
                children: [
                  AppAvatar(
                    key: const Key('profile-avatar'),
                    nickname: state.profile?.nickname ?? '',
                    imageUrl: state.avatarUrl,
                    radius: ModakSize.avatarProfile,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        AppButton.secondary(
                          key: const Key('profile-avatar-pick'),
                          label: state.avatarUrl == null ? '사진 고르기' : '사진 바꾸기',
                          compact: true,
                          isLoading: state.avatarBusy,
                          onPressed: avatarEnabled ? cubit.pickAvatar : null,
                        ),
                        if (state.avatarUrl != null)
                          AppButton.text(
                            key: const Key('profile-avatar-remove'),
                            label: '지우기',
                            compact: true,
                            onPressed: avatarEnabled
                                ? cubit.removeAvatar
                                : null,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const Key('profile-region'),
                controller: _region,
                enabled: !busy,
                textInputAction: TextInputAction.next,
                onChanged: (_) => cubit.clearFailure(),
                decoration: InputDecoration(
                  labelText: '동네',
                  hintText: '예: 망원동',
                  errorText: errorFor('region'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppSectionHeader(
                '관심사',
                trailing: Text(
                  '${state.selected.length}/${ProfileInputPolicy.interestsMax}',
                  style: theme.textTheme.labelMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              InterestChips(
                interests: state.interests,
                selected: state.selected,
                max: ProfileInputPolicy.interestsMax,
                enabled: !busy,
                onToggle: cubit.toggleInterest,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const Key('profile-bio'),
                controller: _bio,
                enabled: !busy,
                minLines: 3,
                maxLines: 5,
                maxLength: ProfileInputPolicy.bioMax,
                onChanged: (_) => cubit.clearFailure(),
                decoration: InputDecoration(
                  labelText: '소개',
                  alignLabelWithHint: true,
                  errorText: errorFor('bio'),
                ),
              ),
              if (!state.ageAlreadyConfirmed)
                AgeConfirmTile(
                  value: state.ageConfirmed,
                  onChanged: busy ? null : cubit.setAgeConfirmed,
                ),
            ],
          ),
        ),
        BottomAction(
          child: AppButton.primary(
            key: const Key('profile-save'),
            label: widget.isEdit ? '저장' : '시작하기',
            isLoading: state.status == ProfileFormStatus.saving,
            onPressed: state.canSave ? _save : null,
          ),
        ),
      ],
    );
  }
}
