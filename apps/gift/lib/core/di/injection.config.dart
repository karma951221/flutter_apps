// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:core/core.dart' as _i494;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:permission/permission.dart' as _i1009;

import '../../data/database/gift_database.dart' as _i1061;
import '../../data/note/drift_note_repository.dart' as _i911;
import '../../data/person/drift_person_repository.dart' as _i719;
import '../../data/person/flutter_contacts_source.dart' as _i241;
import '../../data/record/drift_record_repository.dart' as _i529;
import '../../data/record/drift_record_type_repository.dart' as _i845;
import '../../domain/note/repository/note_repository.dart' as _i865;
import '../../domain/note/usecase/note_use_case.dart' as _i518;
import '../../domain/person/repository/contact_source.dart' as _i272;
import '../../domain/person/repository/person_repository.dart' as _i72;
import '../../domain/person/usecase/person_use_case.dart' as _i839;
import '../../domain/record/repository/record_repository.dart' as _i281;
import '../../domain/record/repository/record_type_repository.dart' as _i746;
import '../../domain/record/usecase/record_use_case.dart' as _i1014;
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
    gh.lazySingleton<_i1061.GiftDatabase>(
      () => registerModule.database,
      dispose: _i291.disposeGiftDatabase,
    );
    gh.lazySingleton<_i272.ContactSource>(() => _i241.FlutterContactsSource());
    gh.lazySingleton<_i1009.PermissionRequester>(
      () => registerModule.contacts,
      instanceName: 'contactsPermission',
    );
    gh.lazySingleton<_i281.RecordRepository>(
      () => _i529.DriftRecordRepository(gh<_i1061.GiftDatabase>()),
    );
    gh.lazySingleton<_i72.PersonRepository>(
      () => _i719.DriftPersonRepository(gh<_i1061.GiftDatabase>()),
    );
    gh.lazySingleton<_i746.RecordTypeRepository>(
      () => _i845.DriftRecordTypeRepository(
        gh<_i1061.GiftDatabase>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i865.NoteRepository>(
      () => _i911.DriftNoteRepository(gh<_i1061.GiftDatabase>()),
    );
    gh.lazySingleton<_i518.NoteUseCase>(
      () => _i518.NoteUseCase(
        gh<_i865.NoteRepository>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i1014.RecordUseCase>(
      () => _i1014.RecordUseCase(
        gh<_i281.RecordRepository>(),
        gh<_i746.RecordTypeRepository>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    gh.lazySingleton<_i839.PersonUseCase>(
      () => _i839.PersonUseCase(
        gh<_i72.PersonRepository>(),
        gh<_i272.ContactSource>(),
        gh<_i494.IdGenerator>(),
        gh<_i494.Clock>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
