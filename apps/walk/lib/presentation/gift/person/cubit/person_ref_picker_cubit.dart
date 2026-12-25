import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:permission/permission.dart';

import '../../../../domain/gift/person/entity/contact_candidate.dart';
import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/policy/person_filter.dart';
import '../../../../domain/gift/person/usecase/person_use_case.dart';
import '../../common/loadable.dart';

part 'person_ref_picker_cubit.freezed.dart';

@freezed
class PersonRefPickerState with _$PersonRefPickerState {
  @override
  final Loadable<List<Person>> people;

  /// 확인하기 전에는 null. 허용일 때만 [contacts] 를 본다.
  @override
  final PermissionStatus? permission;

  /// 이 시트에서 묻고 거부당했다. 아무 말이 없으면 눌러도 안 된 것처럼 보인다.
  @override
  final bool isRefused;
  @override
  final Loadable<List<ContactCandidate>> contacts;
  @override
  final String query;

  const PersonRefPickerState({
    this.people = const Loading(),
    this.permission,
    this.isRefused = false,
    this.contacts = const Loading(),
    this.query = '',
  });

  /// 전화번호부의 이름으로 적어도 찾는다 — 그 연락처는 아래에 다시 나오지 않아서,
  /// 저장한 이름과 다르면 고를 길이 없어진다.
  List<Person> visiblePeople(List<Person> all) {
    final byContact = {
      if (query.trim().isNotEmpty)
        for (final c in contacts.valueOrNull ?? const <ContactCandidate>[])
          if (matchesPersonQuery(c.name, c.phone, query)) ?c.registeredPersonId,
    };
    return [
      for (final p in all)
        if (matchesPersonQuery(p.name, p.phone, query) ||
            byContact.contains(p.id))
          p,
    ];
  }

  /// 이미 주고받은 사람인 연락처는 위에 있으므로 뺀다.
  List<ContactCandidate> visibleContacts(List<ContactCandidate> all) => [
    for (final c in all)
      if (!c.isRegistered && matchesPersonQuery(c.name, c.phone, query)) c,
  ];

  /// 찾는 연락처가 있지만 이미 주고받은 사람이라 위에 보인다.
  bool hasRegisteredMatch(List<ContactCandidate> all) => all.any(
    (c) => c.isRegistered && matchesPersonQuery(c.name, c.phone, query),
  );
}

class PersonRefPickerCubit extends Cubit<PersonRefPickerState>
    with StreamSubscriptions<PersonRefPickerState> {
  PersonRefPickerCubit(this._people, this._permission)
    : super(const PersonRefPickerState()) {
    listenTo(
      _people.watchAll(),
      (result) =>
          emit(state.copyWith(people: nextLoadable(state.people, result))),
    );
    _check();
  }

  final PersonUseCase _people;
  final PermissionRequester _permission;
  bool _isRequesting = false;

  /// 시트를 여는 것만으로는 묻지 않는다. 이름만 적고 끝낼 수도 있다.
  Future<void> _check() async => _apply(await _permission.check());

  /// [전화번호부에서 찾기]를 눌렀을 때. 사용자가 누른 것이라 앞서 거부했어도 묻는다.
  Future<void> request() async {
    if (_isRequesting) return;
    _isRequesting = true;
    final PermissionStatus status;
    try {
      status = await _permission.requestAgain();
    } finally {
      _isRequesting = false;
    }
    if (isClosed) return;
    emit(state.copyWith(isRefused: status != PermissionStatus.granted));
    await _apply(status);
  }

  /// 설정에서 허용하고 돌아왔을 때. 다시 묻지 않고 확인만 한다.
  ///
  /// 권한 창이 닫힐 때도 앱으로 돌아온 것이 된다. 그때는 요청의 답을 기다린다 —
  /// 여기서도 읽으면 연락처를 두 번 읽어 목록이 깜빡인다.
  Future<void> recheck() async {
    if (!_canRecheck) return;
    final status = await _permission.check();
    // 확인하는 사이 사용자가 버튼을 눌렀을 수 있다.
    if (status == PermissionStatus.granted && _canRecheck) await _apply(status);
  }

  bool get _canRecheck =>
      !_isRequesting &&
      state.permission != null &&
      state.permission != PermissionStatus.granted;

  Future<void> openSettings() => _permission.openSettings();

  Future<void> _apply(PermissionStatus status) async {
    if (isClosed) return;
    emit(state.copyWith(permission: status));
    if (status == PermissionStatus.granted) await loadContacts();
  }

  Future<void> loadContacts() async {
    emit(state.copyWith(contacts: const Loading()));
    final result = await _people.contactCandidates();
    if (isClosed) return;
    emit(state.copyWith(contacts: nextLoadable(state.contacts, result)));
  }

  void search(String query) => emit(state.copyWith(query: query));
}
