import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:permission/permission.dart';

import '../../../../domain/gift/person/entity/contact_candidate.dart';
import '../../../../domain/gift/person/entity/import_result.dart';
import '../../../../domain/gift/person/policy/person_filter.dart';
import '../../../../domain/gift/person/usecase/person_use_case.dart';
import '../../common/loadable.dart';

part 'contact_import_cubit.freezed.dart';

@freezed
class ContactImportState with _$ContactImportState {
  /// 권한이 없으면 허용이 아닌 값. 허용이면 [contacts] 를 본다.
  @override
  final PermissionStatus? permission;
  @override
  final Loadable<List<ContactCandidate>> contacts;
  @override
  final String query;

  /// 고른 순서대로. 번호가 겹치면 먼저 고른 사람이 번호를 갖는다.
  @override
  final List<ContactCandidate> selected;
  @override
  final bool isSaving;

  const ContactImportState({
    this.permission,
    this.contacts = const Loading(),
    this.query = '',
    this.selected = const [],
    this.isSaving = false,
  });

  List<ContactCandidate> visibleOf(List<ContactCandidate> all) => [
    for (final c in all)
      if (matchesPersonQuery(c.name, c.phone, query)) c,
  ];
}

class ContactImportCubit extends Cubit<ContactImportState> {
  ContactImportCubit(this._people, this._permission)
    : super(const ContactImportState());

  final PersonUseCase _people;
  final PermissionRequester _permission;

  /// 사용자가 가져오기를 눌러 들어온 것이므로 앞서 거부했어도 다시 묻는다.
  Future<void> start() async => _apply(await _permission.requestAgain());

  /// 설정에서 허용하고 돌아왔을 때. 다시 묻지 않고 확인만 한다.
  Future<void> recheck() async {
    final status = state.permission;
    if (status == null || status == PermissionStatus.granted) return;
    if (await _permission.check() == PermissionStatus.granted) {
      await _apply(PermissionStatus.granted);
    }
  }

  Future<void> openSettings() => _permission.openSettings();

  Future<void> _apply(PermissionStatus status) async {
    if (isClosed) return;
    emit(state.copyWith(permission: status));
    if (status == PermissionStatus.granted) await load();
  }

  Future<void> load() async {
    emit(state.copyWith(contacts: const Loading()));
    final result = await _people.contactCandidates();
    if (isClosed) return;
    emit(state.copyWith(contacts: nextLoadable(state.contacts, result)));
  }

  void search(String query) => emit(state.copyWith(query: query));

  void toggle(ContactCandidate contact) {
    if (contact.isRegistered || state.isSaving) return;
    final selected = [...state.selected];
    if (!selected.remove(contact)) selected.add(contact);
    emit(state.copyWith(selected: selected));
  }

  /// 저장 중이거나 고른 사람이 없으면 null.
  Future<Result<ImportResult>?> import() async {
    if (state.isSaving || state.selected.isEmpty) return null;
    emit(state.copyWith(isSaving: true));
    final result = await _people.importContacts(state.selected);
    if (!isClosed) emit(state.copyWith(isSaving: false));
    return result;
  }
}
