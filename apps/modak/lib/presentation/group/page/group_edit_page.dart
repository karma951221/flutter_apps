import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/group/policy/group_input_policy.dart';
import '../../common/failure_message.dart';
import '../../common/widget/bottom_action.dart';
import '../../common/widget/group_tile.dart';
import '../../common/widget/interest_chips.dart';
import '../cubit/group_edit_cubit.dart';
import '../../../domain/group/entity/cover_change.dart';
import '../cubit/group_edit_state.dart';
import '../../theme/modak_theme.dart';
import '../widget/member_limit_field.dart';

/// 모닥 만들기(/groups/new) · 고치기(/groups/:id/edit). [groupId] 가 null 이면 만들기.
///
/// 대표사진(선택) · 이름(2~30) · 소개(≤500) · 관심사(하나) · 동네(≤30) · 정원(3~100, 기본 30).
/// [GroupInputPolicy] 로 먼저 확인하고, 어긋난 칸 아래에 문구를 보인다.
class GroupEditPage extends StatelessWidget {
  const GroupEditPage({this.groupId, required this.onSaved, super.key});

  final String? groupId;

  /// 저장 뒤 — 만든(고친) 모닥 id.
  final ValueChanged<String> onSaved;

  static const coverFailedMessage = '모닥은 만들었지만 대표사진을 올리지 못했어요. 고치기에서 다시 올려 주세요';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<GroupEditCubit>()..load(groupId),
    child: _GroupEditView(groupId: groupId, onSaved: onSaved),
  );
}

class _GroupEditView extends StatefulWidget {
  const _GroupEditView({required this.groupId, required this.onSaved});

  final String? groupId;

  bool get isEdit => groupId != null;
  final ValueChanged<String> onSaved;

  @override
  State<_GroupEditView> createState() => _GroupEditViewState();
}

class _GroupEditViewState extends State<_GroupEditView> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _region = TextEditingController();

  static const _fieldErrors = {
    'name',
    'description',
    'interestSlug',
    'region',
    'memberLimit',
  };

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _region.dispose();
    super.dispose();
  }

  static String? _fieldOf(Failure failure) => switch (failure) {
    ValidationFailure(:final field) => field,
    _ => null,
  };

  void _onState(BuildContext context, GroupEditState state) {
    switch (state) {
      case GroupEditState(
        status: GroupEditStatus.saved,
        :final savedId?,
        :final coverFailure,
      ):
        if (coverFailure != null) {
          AppSnackBar.warning(
            context,
            message: GroupEditPage.coverFailedMessage,
          );
        } else {
          AppSnackBar.success(
            context,
            message: widget.isEdit ? '모닥을 고쳤어요' : '모닥에 불이 붙었어요',
          );
        }
        widget.onSaved(savedId);
      case GroupEditState(
            status: GroupEditStatus.editing,
            failure: final failure?,
          )
          when !_fieldErrors.contains(_fieldOf(failure)):
        showFailureSnackBar(context, failure);
      default:
        break;
    }
  }

  /// 고치기면 읽기가 끝난 뒤 입력칸에 지금 값을 한 번 채운다.
  void _onLoaded(BuildContext context, GroupEditState state) {
    final group = state.group;
    if (group == null) return;
    _name.text = group.name;
    _description.text = group.description ?? '';
    _region.text = group.region;
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<GroupEditCubit>().save(
      name: _name.text,
      description: _description.text,
      region: _region.text,
    );
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<GroupEditCubit, GroupEditState>(
        listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
        listener: _onState,
      ),
      BlocListener<GroupEditCubit, GroupEditState>(
        listenWhen: (a, b) =>
            a.status == GroupEditStatus.loading &&
            b.status == GroupEditStatus.editing,
        listener: _onLoaded,
      ),
    ],
    child: Scaffold(
      appBar: AppBar(title: Text(widget.isEdit ? '모닥 고치기' : '모닥 만들기')),
      body: SafeArea(
        child: BlocBuilder<GroupEditCubit, GroupEditState>(builder: _body),
      ),
    ),
  );

  Widget _body(BuildContext context, GroupEditState state) {
    final cubit = context.read<GroupEditCubit>();
    switch (state.status) {
      case GroupEditStatus.loading:
        return const AppLoading(delayed: true);
      case GroupEditStatus.loadFailed:
        return Center(
          child: AppPlaceholder(
            icon: Icons.cloud_off_outlined,
            message: failureMessage(
              context,
              state.failure ?? const Failure.unknown(),
            ),
            actionLabel: '다시 시도',
            onAction: () => cubit.load(widget.groupId),
          ),
        );
      case GroupEditStatus.editing ||
          GroupEditStatus.saving ||
          GroupEditStatus.saved:
        break;
    }
    final busy = state.status != GroupEditStatus.editing || state.pickingCover;
    final failure = state.failure;
    String? errorFor(String field) =>
        failure != null && _fieldOf(failure) == field
        ? failureMessage(context, failure)
        : null;
    final theme = Theme.of(context);
    final interestError = errorFor('interestSlug');

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _CoverField(state: state, enabled: !busy),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const Key('group-name'),
                controller: _name,
                enabled: !busy,
                maxLength: GroupInputPolicy.nameMax,
                textInputAction: TextInputAction.next,
                onChanged: (_) => cubit.clearFailure(),
                decoration: InputDecoration(
                  labelText: '모닥 이름',
                  hintText: '예: 망원 보드게임 모닥',
                  errorText: errorFor('name'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const Key('group-region'),
                controller: _region,
                enabled: !busy,
                maxLength: GroupInputPolicy.regionMax,
                textInputAction: TextInputAction.next,
                onChanged: (_) => cubit.clearFailure(),
                decoration: InputDecoration(
                  labelText: '동네',
                  hintText: '예: 망원동',
                  errorText: errorFor('region'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const Key('group-description'),
                controller: _description,
                enabled: !busy,
                minLines: 3,
                maxLines: 6,
                maxLength: GroupInputPolicy.descriptionMax,
                onChanged: (_) => cubit.clearFailure(),
                decoration: InputDecoration(
                  labelText: '소개(선택)',
                  alignLabelWithHint: true,
                  errorText: errorFor('description'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const AppSectionHeader('관심사'),
              const SizedBox(height: AppSpacing.sm),
              InterestChips(
                interests: state.interests,
                selected: {?state.interestSlug},
                enabled: !busy,
                onToggle: cubit.selectInterest,
              ),
              if (interestError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  interestError,
                  key: const Key('group-interest-error'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              MemberLimitField(
                value: state.memberLimit,
                enabled: !busy,
                errorText: errorFor('memberLimit'),
                onChanged: cubit.setMemberLimit,
              ),
            ],
          ),
        ),
        BottomAction(
          child: AppButton.primary(
            key: const Key('group-save'),
            label: widget.isEdit ? '저장' : '모닥 만들기',
            isLoading: state.status == GroupEditStatus.saving,
            onPressed: busy ? null : _save,
          ),
        ),
      ],
    );
  }
}

/// 대표사진 줄 — 미리보기 · 고르기(바꾸기) · 지우기.
class _CoverField extends StatelessWidget {
  const _CoverField({required this.state, required this.enabled});

  final GroupEditState state;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GroupEditCubit>();
    final group = state.group;
    final cover = state.cover;
    final interestLabel = state.interests
        .where((i) => i.slug == state.interestSlug)
        .map((i) => i.label)
        .firstOrNull;
    return Row(
      children: [
        CoverThumb(
          key: const Key('group-cover-preview'),
          bytes: switch (cover) {
            CoverReplace(:final image) => image.bytes,
            _ => null,
          },
          url: cover is CoverKeep ? group?.coverUrl : null,
          fallbackLabel: interestLabel ?? group?.interestLabel ?? '',
          size: ModakSize.coverPreview,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppSectionHeader('대표사진(선택)'),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  AppButton.secondary(
                    key: const Key('group-cover-pick'),
                    label: state.hasCover ? '사진 바꾸기' : '사진 고르기',
                    compact: true,
                    isLoading: state.pickingCover,
                    onPressed: enabled ? cubit.pickCover : null,
                  ),
                  if (state.hasCover)
                    AppButton.text(
                      key: const Key('group-cover-remove'),
                      label: '지우기',
                      compact: true,
                      onPressed: enabled ? cubit.removeCover : null,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
