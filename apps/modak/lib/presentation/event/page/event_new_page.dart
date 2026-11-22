import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/event/policy/event_input_policy.dart';
import '../../common/date_label.dart';
import '../../common/failure_message.dart';
import '../../common/widget/bottom_action.dart';
import '../cubit/event_form_cubit.dart';
import '../cubit/event_form_state.dart';

/// 불 지피기(/groups/:id/events/new) — 제목 · 설명 · 날짜/시간 · 곳 · 정원(선택).
/// `EventInputPolicy` 로 먼저 확인하고, 어긋난 칸 아래에 알린다. 만들면 [onCreated].
class EventNewPage extends StatelessWidget {
  const EventNewPage({
    required this.groupId,
    required this.onCreated,
    super.key,
  });

  final String groupId;

  /// 만든 뒤 — 새 불 id.
  final ValueChanged<String> onCreated;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<EventFormCubit>(param1: groupId),
    child: _EventNewView(onCreated: onCreated),
  );
}

class _EventNewView extends StatefulWidget {
  const _EventNewView({required this.onCreated});

  final ValueChanged<String> onCreated;

  @override
  State<_EventNewView> createState() => _EventNewViewState();
}

class _EventNewViewState extends State<_EventNewView> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _place = TextEditingController();
  final _capacity = TextEditingController();

  static const _fields = {
    'title',
    'description',
    'place',
    'capacity',
    'startsAt',
  };

  /// 날짜는 1년 뒤까지 고른다.
  static const _pickRange = Duration(days: 365);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _place.dispose();
    _capacity.dispose();
    super.dispose();
  }

  static String? _fieldOf(Failure failure) => switch (failure) {
    ValidationFailure(:final field) => field,
    _ => null,
  };

  void _onState(BuildContext context, EventFormState state) {
    switch (state) {
      case EventFormState(status: EventFormStatus.saved, createdId: final id?):
        widget.onCreated(id);
      case EventFormState(failure: final failure?)
          when !_fields.contains(_fieldOf(failure)):
        showFailureSnackBar(context, failure);
      default:
        break;
    }
  }

  Future<void> _pickDay() async {
    final cubit = context.read<EventFormCubit>();
    final now = cubit.now;
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.day ?? today,
      firstDate: today,
      lastDate: today.add(_pickRange),
    );
    if (picked != null) cubit.setDay(picked);
  }

  Future<void> _pickTime() async {
    final cubit = context.read<EventFormCubit>();
    final current = cubit.state.timeOfDay;
    final picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? TimeOfDay.fromDateTime(
              cubit.now.add(const Duration(hours: 1)),
            ).replacing(minute: 0)
          : TimeOfDay(
              hour: current.inHours,
              minute: current.inMinutes.remainder(60),
            ),
    );
    if (picked != null) cubit.setTimeOfDay(picked.hour, picked.minute);
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<EventFormCubit>().submit(
      title: _title.text,
      description: _description.text,
      place: _place.text,
      capacity: _capacity.text,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<EventFormCubit, EventFormState>(
        listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
        listener: _onState,
        child: BlocBuilder<EventFormCubit, EventFormState>(
          builder: (context, state) => Scaffold(
            appBar: AppBar(title: const Text('불 지피기')),
            body: SafeArea(child: _body(context, state)),
          ),
        ),
      );

  Widget _body(BuildContext context, EventFormState state) {
    final cubit = context.read<EventFormCubit>();
    final busy = state.status != EventFormStatus.editing;
    final failure = state.failure;
    String? errorFor(String field) =>
        failure != null && _fieldOf(failure) == field
        ? failureMessage(context, failure)
        : null;
    final theme = Theme.of(context);
    final day = state.day;
    final startsAt = state.startsAt;
    final startsAtError = errorFor('startsAt');

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    TextField(
                      key: const Key('event-title'),
                      controller: _title,
                      enabled: !busy,
                      maxLength: EventInputPolicy.titleMax,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => cubit.clearFailure(),
                      decoration: InputDecoration(
                        labelText: '제목',
                        hintText: '예: 한강 저녁 러닝',
                        errorText: errorFor('title'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      key: const Key('event-description'),
                      controller: _description,
                      enabled: !busy,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: EventInputPolicy.descriptionMax,
                      onChanged: (_) => cubit.clearFailure(),
                      decoration: InputDecoration(
                        labelText: '설명(선택)',
                        alignLabelWithHint: true,
                        errorText: errorFor('description'),
                      ),
                    ),
                  ],
                ),
              ),
              const AppSectionHeader('때'),
              AppListTile(
                key: const Key('event-day'),
                enabled: !busy,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('날짜'),
                subtitle: Text(day == null ? '고르기' : DateLabel.day(day)),
                onTap: _pickDay,
              ),
              AppListTile(
                key: const Key('event-time'),
                enabled: !busy,
                leading: const Icon(Icons.schedule_outlined),
                title: const Text('시간'),
                subtitle: Text(
                  startsAt == null
                      ? (state.timeOfDay == null
                            ? '고르기'
                            : _timeText(state.timeOfDay!))
                      : DateLabel.time(startsAt),
                ),
                onTap: _pickTime,
              ),
              if (startsAtError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Text(
                    startsAtError,
                    key: const Key('event-starts-at-error'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const AppSectionHeader('곳 · 정원'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    TextField(
                      key: const Key('event-place'),
                      controller: _place,
                      enabled: !busy,
                      maxLength: EventInputPolicy.placeMax,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => cubit.clearFailure(),
                      decoration: InputDecoration(
                        labelText: '곳',
                        hintText: '예: 망원한강공원 주차장 앞',
                        errorText: errorFor('place'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      key: const Key('event-capacity'),
                      controller: _capacity,
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => cubit.clearFailure(),
                      decoration: InputDecoration(
                        labelText: '정원(선택)',
                        helperText:
                            '${EventInputPolicy.capacityMin}~${EventInputPolicy.capacityMax}명, 비우면 정원 없이 열어요',
                        errorText: errorFor('capacity'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        BottomAction(
          child: AppButton.primary(
            key: const Key('event-submit'),
            label: '불 지피기',
            isLoading: state.status == EventFormStatus.saving,
            onPressed: state.canSubmit ? _submit : null,
          ),
        ),
      ],
    );
  }

  /// 날짜를 아직 안 골랐을 때의 시각 문구.
  static String _timeText(Duration t) =>
      DateLabel.time(DateTime(2000, 1, 1, t.inHours, t.inMinutes % 60));
}
