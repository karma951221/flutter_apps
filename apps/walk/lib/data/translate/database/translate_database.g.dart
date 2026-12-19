// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'translate_database.dart';

// ignore_for_file: type=lint
class $TranslationsTable extends Translations
    with TableInfo<$TranslationsTable, TranslationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rectMeta = const VerificationMeta('rect');
  @override
  late final GeneratedColumn<String> rect = GeneratedColumn<String>(
    'rect',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetLangMeta = const VerificationMeta(
    'targetLang',
  );
  @override
  late final GeneratedColumn<String> targetLang = GeneratedColumn<String>(
    'target_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _srcLangMeta = const VerificationMeta(
    'srcLang',
  );
  @override
  late final GeneratedColumn<String> srcLang = GeneratedColumn<String>(
    'src_lang',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    createdAt,
    photoPath,
    rect,
    targetLang,
    model,
    status,
    srcLang,
    kind,
    title,
    currency,
    note,
    conversationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranslationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('rect')) {
      context.handle(
        _rectMeta,
        rect.isAcceptableOrUnknown(data['rect']!, _rectMeta),
      );
    } else if (isInserting) {
      context.missing(_rectMeta);
    }
    if (data.containsKey('target_lang')) {
      context.handle(
        _targetLangMeta,
        targetLang.isAcceptableOrUnknown(data['target_lang']!, _targetLangMeta),
      );
    } else if (isInserting) {
      context.missing(_targetLangMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('src_lang')) {
      context.handle(
        _srcLangMeta,
        srcLang.isAcceptableOrUnknown(data['src_lang']!, _srcLangMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TranslationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranslationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      rect: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rect'],
      )!,
      targetLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_lang'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      srcLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}src_lang'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      ),
    );
  }

  @override
  $TranslationsTable createAlias(String alias) {
    return $TranslationsTable(attachedDatabase, alias);
  }
}

class TranslationRow extends DataClass implements Insertable<TranslationRow> {
  final String id;

  /// 여러 장을 한 건으로 묶을 여지(D2). v1 은 늘 null.
  final String? groupId;
  final String createdAt;
  final String photoPath;
  final String rect;
  final String targetLang;
  final String model;

  /// `TranslationStatus` 이름.
  final String status;
  final String? srcLang;

  /// `TranslationKind` 이름.
  final String? kind;
  final String title;
  final String currency;
  final String note;
  final String? conversationId;
  const TranslationRow({
    required this.id,
    this.groupId,
    required this.createdAt,
    required this.photoPath,
    required this.rect,
    required this.targetLang,
    required this.model,
    required this.status,
    this.srcLang,
    this.kind,
    required this.title,
    required this.currency,
    required this.note,
    this.conversationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['photo_path'] = Variable<String>(photoPath);
    map['rect'] = Variable<String>(rect);
    map['target_lang'] = Variable<String>(targetLang);
    map['model'] = Variable<String>(model);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || srcLang != null) {
      map['src_lang'] = Variable<String>(srcLang);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    map['title'] = Variable<String>(title);
    map['currency'] = Variable<String>(currency);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || conversationId != null) {
      map['conversation_id'] = Variable<String>(conversationId);
    }
    return map;
  }

  TranslationsCompanion toCompanion(bool nullToAbsent) {
    return TranslationsCompanion(
      id: Value(id),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      createdAt: Value(createdAt),
      photoPath: Value(photoPath),
      rect: Value(rect),
      targetLang: Value(targetLang),
      model: Value(model),
      status: Value(status),
      srcLang: srcLang == null && nullToAbsent
          ? const Value.absent()
          : Value(srcLang),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      title: Value(title),
      currency: Value(currency),
      note: Value(note),
      conversationId: conversationId == null && nullToAbsent
          ? const Value.absent()
          : Value(conversationId),
    );
  }

  factory TranslationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranslationRow(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      rect: serializer.fromJson<String>(json['rect']),
      targetLang: serializer.fromJson<String>(json['targetLang']),
      model: serializer.fromJson<String>(json['model']),
      status: serializer.fromJson<String>(json['status']),
      srcLang: serializer.fromJson<String?>(json['srcLang']),
      kind: serializer.fromJson<String?>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      currency: serializer.fromJson<String>(json['currency']),
      note: serializer.fromJson<String>(json['note']),
      conversationId: serializer.fromJson<String?>(json['conversationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String?>(groupId),
      'createdAt': serializer.toJson<String>(createdAt),
      'photoPath': serializer.toJson<String>(photoPath),
      'rect': serializer.toJson<String>(rect),
      'targetLang': serializer.toJson<String>(targetLang),
      'model': serializer.toJson<String>(model),
      'status': serializer.toJson<String>(status),
      'srcLang': serializer.toJson<String?>(srcLang),
      'kind': serializer.toJson<String?>(kind),
      'title': serializer.toJson<String>(title),
      'currency': serializer.toJson<String>(currency),
      'note': serializer.toJson<String>(note),
      'conversationId': serializer.toJson<String?>(conversationId),
    };
  }

  TranslationRow copyWith({
    String? id,
    Value<String?> groupId = const Value.absent(),
    String? createdAt,
    String? photoPath,
    String? rect,
    String? targetLang,
    String? model,
    String? status,
    Value<String?> srcLang = const Value.absent(),
    Value<String?> kind = const Value.absent(),
    String? title,
    String? currency,
    String? note,
    Value<String?> conversationId = const Value.absent(),
  }) => TranslationRow(
    id: id ?? this.id,
    groupId: groupId.present ? groupId.value : this.groupId,
    createdAt: createdAt ?? this.createdAt,
    photoPath: photoPath ?? this.photoPath,
    rect: rect ?? this.rect,
    targetLang: targetLang ?? this.targetLang,
    model: model ?? this.model,
    status: status ?? this.status,
    srcLang: srcLang.present ? srcLang.value : this.srcLang,
    kind: kind.present ? kind.value : this.kind,
    title: title ?? this.title,
    currency: currency ?? this.currency,
    note: note ?? this.note,
    conversationId: conversationId.present
        ? conversationId.value
        : this.conversationId,
  );
  TranslationRow copyWithCompanion(TranslationsCompanion data) {
    return TranslationRow(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      rect: data.rect.present ? data.rect.value : this.rect,
      targetLang: data.targetLang.present
          ? data.targetLang.value
          : this.targetLang,
      model: data.model.present ? data.model.value : this.model,
      status: data.status.present ? data.status.value : this.status,
      srcLang: data.srcLang.present ? data.srcLang.value : this.srcLang,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      currency: data.currency.present ? data.currency.value : this.currency,
      note: data.note.present ? data.note.value : this.note,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationRow(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt, ')
          ..write('photoPath: $photoPath, ')
          ..write('rect: $rect, ')
          ..write('targetLang: $targetLang, ')
          ..write('model: $model, ')
          ..write('status: $status, ')
          ..write('srcLang: $srcLang, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('conversationId: $conversationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    createdAt,
    photoPath,
    rect,
    targetLang,
    model,
    status,
    srcLang,
    kind,
    title,
    currency,
    note,
    conversationId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranslationRow &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.createdAt == this.createdAt &&
          other.photoPath == this.photoPath &&
          other.rect == this.rect &&
          other.targetLang == this.targetLang &&
          other.model == this.model &&
          other.status == this.status &&
          other.srcLang == this.srcLang &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.currency == this.currency &&
          other.note == this.note &&
          other.conversationId == this.conversationId);
}

class TranslationsCompanion extends UpdateCompanion<TranslationRow> {
  final Value<String> id;
  final Value<String?> groupId;
  final Value<String> createdAt;
  final Value<String> photoPath;
  final Value<String> rect;
  final Value<String> targetLang;
  final Value<String> model;
  final Value<String> status;
  final Value<String?> srcLang;
  final Value<String?> kind;
  final Value<String> title;
  final Value<String> currency;
  final Value<String> note;
  final Value<String?> conversationId;
  final Value<int> rowid;
  const TranslationsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.rect = const Value.absent(),
    this.targetLang = const Value.absent(),
    this.model = const Value.absent(),
    this.status = const Value.absent(),
    this.srcLang = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TranslationsCompanion.insert({
    required String id,
    this.groupId = const Value.absent(),
    required String createdAt,
    required String photoPath,
    required String rect,
    required String targetLang,
    required String model,
    required String status,
    this.srcLang = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.currency = const Value.absent(),
    this.note = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       photoPath = Value(photoPath),
       rect = Value(rect),
       targetLang = Value(targetLang),
       model = Value(model),
       status = Value(status);
  static Insertable<TranslationRow> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? createdAt,
    Expression<String>? photoPath,
    Expression<String>? rect,
    Expression<String>? targetLang,
    Expression<String>? model,
    Expression<String>? status,
    Expression<String>? srcLang,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? currency,
    Expression<String>? note,
    Expression<String>? conversationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (createdAt != null) 'created_at': createdAt,
      if (photoPath != null) 'photo_path': photoPath,
      if (rect != null) 'rect': rect,
      if (targetLang != null) 'target_lang': targetLang,
      if (model != null) 'model': model,
      if (status != null) 'status': status,
      if (srcLang != null) 'src_lang': srcLang,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (currency != null) 'currency': currency,
      if (note != null) 'note': note,
      if (conversationId != null) 'conversation_id': conversationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TranslationsCompanion copyWith({
    Value<String>? id,
    Value<String?>? groupId,
    Value<String>? createdAt,
    Value<String>? photoPath,
    Value<String>? rect,
    Value<String>? targetLang,
    Value<String>? model,
    Value<String>? status,
    Value<String?>? srcLang,
    Value<String?>? kind,
    Value<String>? title,
    Value<String>? currency,
    Value<String>? note,
    Value<String?>? conversationId,
    Value<int>? rowid,
  }) {
    return TranslationsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      createdAt: createdAt ?? this.createdAt,
      photoPath: photoPath ?? this.photoPath,
      rect: rect ?? this.rect,
      targetLang: targetLang ?? this.targetLang,
      model: model ?? this.model,
      status: status ?? this.status,
      srcLang: srcLang ?? this.srcLang,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      currency: currency ?? this.currency,
      note: note ?? this.note,
      conversationId: conversationId ?? this.conversationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (rect.present) {
      map['rect'] = Variable<String>(rect.value);
    }
    if (targetLang.present) {
      map['target_lang'] = Variable<String>(targetLang.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (srcLang.present) {
      map['src_lang'] = Variable<String>(srcLang.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('createdAt: $createdAt, ')
          ..write('photoPath: $photoPath, ')
          ..write('rect: $rect, ')
          ..write('targetLang: $targetLang, ')
          ..write('model: $model, ')
          ..write('status: $status, ')
          ..write('srcLang: $srcLang, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('currency: $currency, ')
          ..write('note: $note, ')
          ..write('conversationId: $conversationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TranslationLinesTable extends TranslationLines
    with TableInfo<$TranslationLinesTable, TranslationLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TranslationLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _translationIdMeta = const VerificationMeta(
    'translationId',
  );
  @override
  late final GeneratedColumn<String> translationId = GeneratedColumn<String>(
    'translation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _origMeta = const VerificationMeta('orig');
  @override
  late final GeneratedColumn<String> orig = GeneratedColumn<String>(
    'orig',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trMeta = const VerificationMeta('tr');
  @override
  late final GeneratedColumn<String> tr = GeneratedColumn<String>(
    'tr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descMeta = const VerificationMeta('desc');
  @override
  late final GeneratedColumn<String> desc = GeneratedColumn<String>(
    'desc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<String> price = GeneratedColumn<String>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    translationId,
    seq,
    type,
    orig,
    tr,
    reading,
    desc,
    price,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translation_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranslationLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('translation_id')) {
      context.handle(
        _translationIdMeta,
        translationId.isAcceptableOrUnknown(
          data['translation_id']!,
          _translationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('orig')) {
      context.handle(
        _origMeta,
        orig.isAcceptableOrUnknown(data['orig']!, _origMeta),
      );
    } else if (isInserting) {
      context.missing(_origMeta);
    }
    if (data.containsKey('tr')) {
      context.handle(_trMeta, tr.isAcceptableOrUnknown(data['tr']!, _trMeta));
    } else if (isInserting) {
      context.missing(_trMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('desc')) {
      context.handle(
        _descMeta,
        desc.isAcceptableOrUnknown(data['desc']!, _descMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {translationId, seq};
  @override
  TranslationLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranslationLineRow(
      translationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      orig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}orig'],
      )!,
      tr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tr'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      desc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desc'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price'],
      )!,
    );
  }

  @override
  $TranslationLinesTable createAlias(String alias) {
    return $TranslationLinesTable(attachedDatabase, alias);
  }
}

class TranslationLineRow extends DataClass
    implements Insertable<TranslationLineRow> {
  final String translationId;
  final int seq;
  final String type;
  final String orig;
  final String tr;
  final String reading;
  final String desc;
  final String price;
  const TranslationLineRow({
    required this.translationId,
    required this.seq,
    required this.type,
    required this.orig,
    required this.tr,
    required this.reading,
    required this.desc,
    required this.price,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['translation_id'] = Variable<String>(translationId);
    map['seq'] = Variable<int>(seq);
    map['type'] = Variable<String>(type);
    map['orig'] = Variable<String>(orig);
    map['tr'] = Variable<String>(tr);
    map['reading'] = Variable<String>(reading);
    map['desc'] = Variable<String>(desc);
    map['price'] = Variable<String>(price);
    return map;
  }

  TranslationLinesCompanion toCompanion(bool nullToAbsent) {
    return TranslationLinesCompanion(
      translationId: Value(translationId),
      seq: Value(seq),
      type: Value(type),
      orig: Value(orig),
      tr: Value(tr),
      reading: Value(reading),
      desc: Value(desc),
      price: Value(price),
    );
  }

  factory TranslationLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranslationLineRow(
      translationId: serializer.fromJson<String>(json['translationId']),
      seq: serializer.fromJson<int>(json['seq']),
      type: serializer.fromJson<String>(json['type']),
      orig: serializer.fromJson<String>(json['orig']),
      tr: serializer.fromJson<String>(json['tr']),
      reading: serializer.fromJson<String>(json['reading']),
      desc: serializer.fromJson<String>(json['desc']),
      price: serializer.fromJson<String>(json['price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'translationId': serializer.toJson<String>(translationId),
      'seq': serializer.toJson<int>(seq),
      'type': serializer.toJson<String>(type),
      'orig': serializer.toJson<String>(orig),
      'tr': serializer.toJson<String>(tr),
      'reading': serializer.toJson<String>(reading),
      'desc': serializer.toJson<String>(desc),
      'price': serializer.toJson<String>(price),
    };
  }

  TranslationLineRow copyWith({
    String? translationId,
    int? seq,
    String? type,
    String? orig,
    String? tr,
    String? reading,
    String? desc,
    String? price,
  }) => TranslationLineRow(
    translationId: translationId ?? this.translationId,
    seq: seq ?? this.seq,
    type: type ?? this.type,
    orig: orig ?? this.orig,
    tr: tr ?? this.tr,
    reading: reading ?? this.reading,
    desc: desc ?? this.desc,
    price: price ?? this.price,
  );
  TranslationLineRow copyWithCompanion(TranslationLinesCompanion data) {
    return TranslationLineRow(
      translationId: data.translationId.present
          ? data.translationId.value
          : this.translationId,
      seq: data.seq.present ? data.seq.value : this.seq,
      type: data.type.present ? data.type.value : this.type,
      orig: data.orig.present ? data.orig.value : this.orig,
      tr: data.tr.present ? data.tr.value : this.tr,
      reading: data.reading.present ? data.reading.value : this.reading,
      desc: data.desc.present ? data.desc.value : this.desc,
      price: data.price.present ? data.price.value : this.price,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationLineRow(')
          ..write('translationId: $translationId, ')
          ..write('seq: $seq, ')
          ..write('type: $type, ')
          ..write('orig: $orig, ')
          ..write('tr: $tr, ')
          ..write('reading: $reading, ')
          ..write('desc: $desc, ')
          ..write('price: $price')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(translationId, seq, type, orig, tr, reading, desc, price);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranslationLineRow &&
          other.translationId == this.translationId &&
          other.seq == this.seq &&
          other.type == this.type &&
          other.orig == this.orig &&
          other.tr == this.tr &&
          other.reading == this.reading &&
          other.desc == this.desc &&
          other.price == this.price);
}

class TranslationLinesCompanion extends UpdateCompanion<TranslationLineRow> {
  final Value<String> translationId;
  final Value<int> seq;
  final Value<String> type;
  final Value<String> orig;
  final Value<String> tr;
  final Value<String> reading;
  final Value<String> desc;
  final Value<String> price;
  final Value<int> rowid;
  const TranslationLinesCompanion({
    this.translationId = const Value.absent(),
    this.seq = const Value.absent(),
    this.type = const Value.absent(),
    this.orig = const Value.absent(),
    this.tr = const Value.absent(),
    this.reading = const Value.absent(),
    this.desc = const Value.absent(),
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TranslationLinesCompanion.insert({
    required String translationId,
    required int seq,
    required String type,
    required String orig,
    required String tr,
    this.reading = const Value.absent(),
    this.desc = const Value.absent(),
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : translationId = Value(translationId),
       seq = Value(seq),
       type = Value(type),
       orig = Value(orig),
       tr = Value(tr);
  static Insertable<TranslationLineRow> custom({
    Expression<String>? translationId,
    Expression<int>? seq,
    Expression<String>? type,
    Expression<String>? orig,
    Expression<String>? tr,
    Expression<String>? reading,
    Expression<String>? desc,
    Expression<String>? price,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (translationId != null) 'translation_id': translationId,
      if (seq != null) 'seq': seq,
      if (type != null) 'type': type,
      if (orig != null) 'orig': orig,
      if (tr != null) 'tr': tr,
      if (reading != null) 'reading': reading,
      if (desc != null) 'desc': desc,
      if (price != null) 'price': price,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TranslationLinesCompanion copyWith({
    Value<String>? translationId,
    Value<int>? seq,
    Value<String>? type,
    Value<String>? orig,
    Value<String>? tr,
    Value<String>? reading,
    Value<String>? desc,
    Value<String>? price,
    Value<int>? rowid,
  }) {
    return TranslationLinesCompanion(
      translationId: translationId ?? this.translationId,
      seq: seq ?? this.seq,
      type: type ?? this.type,
      orig: orig ?? this.orig,
      tr: tr ?? this.tr,
      reading: reading ?? this.reading,
      desc: desc ?? this.desc,
      price: price ?? this.price,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (translationId.present) {
      map['translation_id'] = Variable<String>(translationId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (orig.present) {
      map['orig'] = Variable<String>(orig.value);
    }
    if (tr.present) {
      map['tr'] = Variable<String>(tr.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (desc.present) {
      map['desc'] = Variable<String>(desc.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(price.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationLinesCompanion(')
          ..write('translationId: $translationId, ')
          ..write('seq: $seq, ')
          ..write('type: $type, ')
          ..write('orig: $orig, ')
          ..write('tr: $tr, ')
          ..write('reading: $reading, ')
          ..write('desc: $desc, ')
          ..write('price: $price, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TranslateDatabase extends GeneratedDatabase {
  _$TranslateDatabase(QueryExecutor e) : super(e);
  $TranslateDatabaseManager get managers => $TranslateDatabaseManager(this);
  late final $TranslationsTable translations = $TranslationsTable(this);
  late final $TranslationLinesTable translationLines = $TranslationLinesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    translations,
    translationLines,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$TranslationsTableCreateCompanionBuilder =
    TranslationsCompanion Function({
      required String id,
      Value<String?> groupId,
      required String createdAt,
      required String photoPath,
      required String rect,
      required String targetLang,
      required String model,
      required String status,
      Value<String?> srcLang,
      Value<String?> kind,
      Value<String> title,
      Value<String> currency,
      Value<String> note,
      Value<String?> conversationId,
      Value<int> rowid,
    });
typedef $$TranslationsTableUpdateCompanionBuilder =
    TranslationsCompanion Function({
      Value<String> id,
      Value<String?> groupId,
      Value<String> createdAt,
      Value<String> photoPath,
      Value<String> rect,
      Value<String> targetLang,
      Value<String> model,
      Value<String> status,
      Value<String?> srcLang,
      Value<String?> kind,
      Value<String> title,
      Value<String> currency,
      Value<String> note,
      Value<String?> conversationId,
      Value<int> rowid,
    });

class $$TranslationsTableFilterComposer
    extends Composer<_$TranslateDatabase, $TranslationsTable> {
  $$TranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rect => $composableBuilder(
    column: $table.rect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get srcLang => $composableBuilder(
    column: $table.srcLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationsTableOrderingComposer
    extends Composer<_$TranslateDatabase, $TranslationsTable> {
  $$TranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rect => $composableBuilder(
    column: $table.rect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get srcLang => $composableBuilder(
    column: $table.srcLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationsTableAnnotationComposer
    extends Composer<_$TranslateDatabase, $TranslationsTable> {
  $$TranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get rect =>
      $composableBuilder(column: $table.rect, builder: (column) => column);

  GeneratedColumn<String> get targetLang => $composableBuilder(
    column: $table.targetLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get srcLang =>
      $composableBuilder(column: $table.srcLang, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );
}

class $$TranslationsTableTableManager
    extends
        RootTableManager<
          _$TranslateDatabase,
          $TranslationsTable,
          TranslationRow,
          $$TranslationsTableFilterComposer,
          $$TranslationsTableOrderingComposer,
          $$TranslationsTableAnnotationComposer,
          $$TranslationsTableCreateCompanionBuilder,
          $$TranslationsTableUpdateCompanionBuilder,
          (
            TranslationRow,
            BaseReferences<
              _$TranslateDatabase,
              $TranslationsTable,
              TranslationRow
            >,
          ),
          TranslationRow,
          PrefetchHooks Function()
        > {
  $$TranslationsTableTableManager(
    _$TranslateDatabase db,
    $TranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<String> rect = const Value.absent(),
                Value<String> targetLang = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> srcLang = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> conversationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranslationsCompanion(
                id: id,
                groupId: groupId,
                createdAt: createdAt,
                photoPath: photoPath,
                rect: rect,
                targetLang: targetLang,
                model: model,
                status: status,
                srcLang: srcLang,
                kind: kind,
                title: title,
                currency: currency,
                note: note,
                conversationId: conversationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> groupId = const Value.absent(),
                required String createdAt,
                required String photoPath,
                required String rect,
                required String targetLang,
                required String model,
                required String status,
                Value<String?> srcLang = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> conversationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranslationsCompanion.insert(
                id: id,
                groupId: groupId,
                createdAt: createdAt,
                photoPath: photoPath,
                rect: rect,
                targetLang: targetLang,
                model: model,
                status: status,
                srcLang: srcLang,
                kind: kind,
                title: title,
                currency: currency,
                note: note,
                conversationId: conversationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$TranslateDatabase,
      $TranslationsTable,
      TranslationRow,
      $$TranslationsTableFilterComposer,
      $$TranslationsTableOrderingComposer,
      $$TranslationsTableAnnotationComposer,
      $$TranslationsTableCreateCompanionBuilder,
      $$TranslationsTableUpdateCompanionBuilder,
      (
        TranslationRow,
        BaseReferences<_$TranslateDatabase, $TranslationsTable, TranslationRow>,
      ),
      TranslationRow,
      PrefetchHooks Function()
    >;
typedef $$TranslationLinesTableCreateCompanionBuilder =
    TranslationLinesCompanion Function({
      required String translationId,
      required int seq,
      required String type,
      required String orig,
      required String tr,
      Value<String> reading,
      Value<String> desc,
      Value<String> price,
      Value<int> rowid,
    });
typedef $$TranslationLinesTableUpdateCompanionBuilder =
    TranslationLinesCompanion Function({
      Value<String> translationId,
      Value<int> seq,
      Value<String> type,
      Value<String> orig,
      Value<String> tr,
      Value<String> reading,
      Value<String> desc,
      Value<String> price,
      Value<int> rowid,
    });

class $$TranslationLinesTableFilterComposer
    extends Composer<_$TranslateDatabase, $TranslationLinesTable> {
  $$TranslationLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orig => $composableBuilder(
    column: $table.orig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tr => $composableBuilder(
    column: $table.tr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TranslationLinesTableOrderingComposer
    extends Composer<_$TranslateDatabase, $TranslationLinesTable> {
  $$TranslationLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orig => $composableBuilder(
    column: $table.orig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tr => $composableBuilder(
    column: $table.tr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TranslationLinesTableAnnotationComposer
    extends Composer<_$TranslateDatabase, $TranslationLinesTable> {
  $$TranslationLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get orig =>
      $composableBuilder(column: $table.orig, builder: (column) => column);

  GeneratedColumn<String> get tr =>
      $composableBuilder(column: $table.tr, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get desc =>
      $composableBuilder(column: $table.desc, builder: (column) => column);

  GeneratedColumn<String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);
}

class $$TranslationLinesTableTableManager
    extends
        RootTableManager<
          _$TranslateDatabase,
          $TranslationLinesTable,
          TranslationLineRow,
          $$TranslationLinesTableFilterComposer,
          $$TranslationLinesTableOrderingComposer,
          $$TranslationLinesTableAnnotationComposer,
          $$TranslationLinesTableCreateCompanionBuilder,
          $$TranslationLinesTableUpdateCompanionBuilder,
          (
            TranslationLineRow,
            BaseReferences<
              _$TranslateDatabase,
              $TranslationLinesTable,
              TranslationLineRow
            >,
          ),
          TranslationLineRow,
          PrefetchHooks Function()
        > {
  $$TranslationLinesTableTableManager(
    _$TranslateDatabase db,
    $TranslationLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TranslationLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TranslationLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TranslationLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> translationId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> orig = const Value.absent(),
                Value<String> tr = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> desc = const Value.absent(),
                Value<String> price = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranslationLinesCompanion(
                translationId: translationId,
                seq: seq,
                type: type,
                orig: orig,
                tr: tr,
                reading: reading,
                desc: desc,
                price: price,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String translationId,
                required int seq,
                required String type,
                required String orig,
                required String tr,
                Value<String> reading = const Value.absent(),
                Value<String> desc = const Value.absent(),
                Value<String> price = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TranslationLinesCompanion.insert(
                translationId: translationId,
                seq: seq,
                type: type,
                orig: orig,
                tr: tr,
                reading: reading,
                desc: desc,
                price: price,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TranslationLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$TranslateDatabase,
      $TranslationLinesTable,
      TranslationLineRow,
      $$TranslationLinesTableFilterComposer,
      $$TranslationLinesTableOrderingComposer,
      $$TranslationLinesTableAnnotationComposer,
      $$TranslationLinesTableCreateCompanionBuilder,
      $$TranslationLinesTableUpdateCompanionBuilder,
      (
        TranslationLineRow,
        BaseReferences<
          _$TranslateDatabase,
          $TranslationLinesTable,
          TranslationLineRow
        >,
      ),
      TranslationLineRow,
      PrefetchHooks Function()
    >;

class $TranslateDatabaseManager {
  final _$TranslateDatabase _db;
  $TranslateDatabaseManager(this._db);
  $$TranslationsTableTableManager get translations =>
      $$TranslationsTableTableManager(_db, _db.translations);
  $$TranslationLinesTableTableManager get translationLines =>
      $$TranslationLinesTableTableManager(_db, _db.translationLines);
}
