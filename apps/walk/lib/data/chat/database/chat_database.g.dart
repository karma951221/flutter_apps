// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_database.dart';

// ignore_for_file: type=lint
class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, ConversationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleEditedMeta = const VerificationMeta(
    'titleEdited',
  );
  @override
  late final GeneratedColumn<bool> titleEdited = GeneratedColumn<bool>(
    'title_edited',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("title_edited" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memorizedSeqMeta = const VerificationMeta(
    'memorizedSeq',
  );
  @override
  late final GeneratedColumn<int> memorizedSeq = GeneratedColumn<int>(
    'memorized_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _personaSeqMeta = const VerificationMeta(
    'personaSeq',
  );
  @override
  late final GeneratedColumn<int> personaSeq = GeneratedColumn<int>(
    'persona_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    titleEdited,
    createdAt,
    updatedAt,
    memorizedSeq,
    personaSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConversationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('title_edited')) {
      context.handle(
        _titleEditedMeta,
        titleEdited.isAcceptableOrUnknown(
          data['title_edited']!,
          _titleEditedMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('memorized_seq')) {
      context.handle(
        _memorizedSeqMeta,
        memorizedSeq.isAcceptableOrUnknown(
          data['memorized_seq']!,
          _memorizedSeqMeta,
        ),
      );
    }
    if (data.containsKey('persona_seq')) {
      context.handle(
        _personaSeqMeta,
        personaSeq.isAcceptableOrUnknown(data['persona_seq']!, _personaSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConversationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConversationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      titleEdited: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}title_edited'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      memorizedSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}memorized_seq'],
      ),
      personaSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}persona_seq'],
      ),
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class ConversationRow extends DataClass implements Insertable<ConversationRow> {
  final String id;
  final String title;
  final bool titleEdited;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 자동 기억이 정리를 마친 마지막 턴 seq(v4). 새 대화는 0 으로 만든다. null 은 v4 전에
  /// 있던 대화(또는 그런 백업에서 돌아온 대화) — 자동 기억이 돌아보지 않는다.
  final int? memorizedSeq;

  /// 성향 배우기("AI가 아는 나")가 돌아본 마지막 턴 seq(v6). 새 대화는 0, v6 으로 올릴 때 있던 대화도
  /// 0(지난 대화에서 배운다). null 은 v6 전 백업에서 돌아온 대화 — 돌아보지 않는다.
  final int? personaSeq;
  const ConversationRow({
    required this.id,
    required this.title,
    required this.titleEdited,
    required this.createdAt,
    required this.updatedAt,
    this.memorizedSeq,
    this.personaSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['title_edited'] = Variable<bool>(titleEdited);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || memorizedSeq != null) {
      map['memorized_seq'] = Variable<int>(memorizedSeq);
    }
    if (!nullToAbsent || personaSeq != null) {
      map['persona_seq'] = Variable<int>(personaSeq);
    }
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      id: Value(id),
      title: Value(title),
      titleEdited: Value(titleEdited),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      memorizedSeq: memorizedSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(memorizedSeq),
      personaSeq: personaSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(personaSeq),
    );
  }

  factory ConversationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConversationRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      titleEdited: serializer.fromJson<bool>(json['titleEdited']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      memorizedSeq: serializer.fromJson<int?>(json['memorizedSeq']),
      personaSeq: serializer.fromJson<int?>(json['personaSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'titleEdited': serializer.toJson<bool>(titleEdited),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'memorizedSeq': serializer.toJson<int?>(memorizedSeq),
      'personaSeq': serializer.toJson<int?>(personaSeq),
    };
  }

  ConversationRow copyWith({
    String? id,
    String? title,
    bool? titleEdited,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<int?> memorizedSeq = const Value.absent(),
    Value<int?> personaSeq = const Value.absent(),
  }) => ConversationRow(
    id: id ?? this.id,
    title: title ?? this.title,
    titleEdited: titleEdited ?? this.titleEdited,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    memorizedSeq: memorizedSeq.present ? memorizedSeq.value : this.memorizedSeq,
    personaSeq: personaSeq.present ? personaSeq.value : this.personaSeq,
  );
  ConversationRow copyWithCompanion(ConversationsCompanion data) {
    return ConversationRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      titleEdited: data.titleEdited.present
          ? data.titleEdited.value
          : this.titleEdited,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      memorizedSeq: data.memorizedSeq.present
          ? data.memorizedSeq.value
          : this.memorizedSeq,
      personaSeq: data.personaSeq.present
          ? data.personaSeq.value
          : this.personaSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConversationRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleEdited: $titleEdited, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('memorizedSeq: $memorizedSeq, ')
          ..write('personaSeq: $personaSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    titleEdited,
    createdAt,
    updatedAt,
    memorizedSeq,
    personaSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConversationRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.titleEdited == this.titleEdited &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.memorizedSeq == this.memorizedSeq &&
          other.personaSeq == this.personaSeq);
}

class ConversationsCompanion extends UpdateCompanion<ConversationRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<bool> titleEdited;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int?> memorizedSeq;
  final Value<int?> personaSeq;
  final Value<int> rowid;
  const ConversationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.titleEdited = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.memorizedSeq = const Value.absent(),
    this.personaSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationsCompanion.insert({
    required String id,
    required String title,
    this.titleEdited = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.memorizedSeq = const Value.absent(),
    this.personaSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ConversationRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<bool>? titleEdited,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? memorizedSeq,
    Expression<int>? personaSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (titleEdited != null) 'title_edited': titleEdited,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (memorizedSeq != null) 'memorized_seq': memorizedSeq,
      if (personaSeq != null) 'persona_seq': personaSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<bool>? titleEdited,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int?>? memorizedSeq,
    Value<int?>? personaSeq,
    Value<int>? rowid,
  }) {
    return ConversationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      titleEdited: titleEdited ?? this.titleEdited,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      memorizedSeq: memorizedSeq ?? this.memorizedSeq,
      personaSeq: personaSeq ?? this.personaSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (titleEdited.present) {
      map['title_edited'] = Variable<bool>(titleEdited.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (memorizedSeq.present) {
      map['memorized_seq'] = Variable<int>(memorizedSeq.value);
    }
    if (personaSeq.present) {
      map['persona_seq'] = Variable<int>(personaSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleEdited: $titleEdited, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('memorizedSeq: $memorizedSeq, ')
          ..write('personaSeq: $personaSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatTurnsTable extends ChatTurns
    with TableInfo<$ChatTurnsTable, ChatTurnRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatTurnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES conversations (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  citedEntryIds = GeneratedColumn<String>(
    'cited_entry_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($ChatTurnsTable.$convertercitedEntryIds);
  static const VerificationMeta _stoppedMeta = const VerificationMeta(
    'stopped',
  );
  @override
  late final GeneratedColumn<bool> stopped = GeneratedColumn<bool>(
    'stopped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stopped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ChatVendor, String> vendor =
      GeneratedColumn<String>(
        'vendor',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ChatVendor>($ChatTurnsTable.$convertervendor);
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _askedAtMeta = const VerificationMeta(
    'askedAt',
  );
  @override
  late final GeneratedColumn<DateTime> askedAt = GeneratedColumn<DateTime>(
    'asked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attachmentsMeta = const VerificationMeta(
    'attachments',
  );
  @override
  late final GeneratedColumn<String> attachments = GeneratedColumn<String>(
    'attachments',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AnswerRating?, String> rating =
      GeneratedColumn<String>(
        'rating',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<AnswerRating?>($ChatTurnsTable.$converterratingn);
  static const VerificationMeta _dislikeReasonsMeta = const VerificationMeta(
    'dislikeReasons',
  );
  @override
  late final GeneratedColumn<String> dislikeReasons = GeneratedColumn<String>(
    'dislike_reasons',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feedbackNoteMeta = const VerificationMeta(
    'feedbackNote',
  );
  @override
  late final GeneratedColumn<String> feedbackNote = GeneratedColumn<String>(
    'feedback_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratedAtMeta = const VerificationMeta(
    'ratedAt',
  );
  @override
  late final GeneratedColumn<DateTime> ratedAt = GeneratedColumn<DateTime>(
    'rated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AnswerRating?, String>
  learnedRating = GeneratedColumn<String>(
    'learned_rating',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<AnswerRating?>($ChatTurnsTable.$converterlearnedRatingn);
  @override
  List<GeneratedColumn> get $columns => [
    conversationId,
    seq,
    question,
    answer,
    citedEntryIds,
    stopped,
    vendor,
    model,
    askedAt,
    attachments,
    rating,
    dislikeReasons,
    feedbackNote,
    ratedAt,
    learnedRating,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_turns';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatTurnRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('stopped')) {
      context.handle(
        _stoppedMeta,
        stopped.isAcceptableOrUnknown(data['stopped']!, _stoppedMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('asked_at')) {
      context.handle(
        _askedAtMeta,
        askedAt.isAcceptableOrUnknown(data['asked_at']!, _askedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_askedAtMeta);
    }
    if (data.containsKey('attachments')) {
      context.handle(
        _attachmentsMeta,
        attachments.isAcceptableOrUnknown(
          data['attachments']!,
          _attachmentsMeta,
        ),
      );
    }
    if (data.containsKey('dislike_reasons')) {
      context.handle(
        _dislikeReasonsMeta,
        dislikeReasons.isAcceptableOrUnknown(
          data['dislike_reasons']!,
          _dislikeReasonsMeta,
        ),
      );
    }
    if (data.containsKey('feedback_note')) {
      context.handle(
        _feedbackNoteMeta,
        feedbackNote.isAcceptableOrUnknown(
          data['feedback_note']!,
          _feedbackNoteMeta,
        ),
      );
    }
    if (data.containsKey('rated_at')) {
      context.handle(
        _ratedAtMeta,
        ratedAt.isAcceptableOrUnknown(data['rated_at']!, _ratedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {conversationId, seq};
  @override
  ChatTurnRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatTurnRow(
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      citedEntryIds: $ChatTurnsTable.$convertercitedEntryIds.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cited_entry_ids'],
        )!,
      ),
      stopped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stopped'],
      )!,
      vendor: $ChatTurnsTable.$convertervendor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vendor'],
        )!,
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      askedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}asked_at'],
      )!,
      attachments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachments'],
      )!,
      rating: $ChatTurnsTable.$converterratingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rating'],
        ),
      ),
      dislikeReasons: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dislike_reasons'],
      ),
      feedbackNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feedback_note'],
      ),
      ratedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rated_at'],
      ),
      learnedRating: $ChatTurnsTable.$converterlearnedRatingn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}learned_rating'],
        ),
      ),
    );
  }

  @override
  $ChatTurnsTable createAlias(String alias) {
    return $ChatTurnsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertercitedEntryIds =
      const StringListConverter();
  static JsonTypeConverter2<ChatVendor, String, String> $convertervendor =
      const EnumNameConverter<ChatVendor>(ChatVendor.values);
  static JsonTypeConverter2<AnswerRating, String, String> $converterrating =
      const EnumNameConverter<AnswerRating>(AnswerRating.values);
  static JsonTypeConverter2<AnswerRating?, String?, String?> $converterratingn =
      JsonTypeConverter2.asNullable($converterrating);
  static JsonTypeConverter2<AnswerRating, String, String>
  $converterlearnedRating = const EnumNameConverter<AnswerRating>(
    AnswerRating.values,
  );
  static JsonTypeConverter2<AnswerRating?, String?, String?>
  $converterlearnedRatingn = JsonTypeConverter2.asNullable(
    $converterlearnedRating,
  );
}

class ChatTurnRow extends DataClass implements Insertable<ChatTurnRow> {
  final String conversationId;
  final int seq;
  final String question;
  final String answer;
  final List<String> citedEntryIds;
  final bool stopped;
  final ChatVendor vendor;
  final String model;
  final DateTime askedAt;

  /// 첨부 ref(이름 · 종류 · 작업 폴더 경로) JSON 배열. 본문은 두지 않는다.
  final String attachments;

  /// 답 평가(v6) — `up` / `down` / null. 아래 넷도 모두 null 허용(예전 백업에는 열이 없다).
  final AnswerRating? rating;

  /// 싫어요 이유 enum 이름 JSON 배열.
  final String? dislikeReasons;

  /// 싫어요 한 줄 글.
  final String? feedbackNote;
  final DateTime? ratedAt;

  /// 성향 배우기가 마지막으로 배운 평가 값. rating 과 다르면 다시 배운다.
  final AnswerRating? learnedRating;
  const ChatTurnRow({
    required this.conversationId,
    required this.seq,
    required this.question,
    required this.answer,
    required this.citedEntryIds,
    required this.stopped,
    required this.vendor,
    required this.model,
    required this.askedAt,
    required this.attachments,
    this.rating,
    this.dislikeReasons,
    this.feedbackNote,
    this.ratedAt,
    this.learnedRating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['conversation_id'] = Variable<String>(conversationId);
    map['seq'] = Variable<int>(seq);
    map['question'] = Variable<String>(question);
    map['answer'] = Variable<String>(answer);
    {
      map['cited_entry_ids'] = Variable<String>(
        $ChatTurnsTable.$convertercitedEntryIds.toSql(citedEntryIds),
      );
    }
    map['stopped'] = Variable<bool>(stopped);
    {
      map['vendor'] = Variable<String>(
        $ChatTurnsTable.$convertervendor.toSql(vendor),
      );
    }
    map['model'] = Variable<String>(model);
    map['asked_at'] = Variable<DateTime>(askedAt);
    map['attachments'] = Variable<String>(attachments);
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<String>(
        $ChatTurnsTable.$converterratingn.toSql(rating),
      );
    }
    if (!nullToAbsent || dislikeReasons != null) {
      map['dislike_reasons'] = Variable<String>(dislikeReasons);
    }
    if (!nullToAbsent || feedbackNote != null) {
      map['feedback_note'] = Variable<String>(feedbackNote);
    }
    if (!nullToAbsent || ratedAt != null) {
      map['rated_at'] = Variable<DateTime>(ratedAt);
    }
    if (!nullToAbsent || learnedRating != null) {
      map['learned_rating'] = Variable<String>(
        $ChatTurnsTable.$converterlearnedRatingn.toSql(learnedRating),
      );
    }
    return map;
  }

  ChatTurnsCompanion toCompanion(bool nullToAbsent) {
    return ChatTurnsCompanion(
      conversationId: Value(conversationId),
      seq: Value(seq),
      question: Value(question),
      answer: Value(answer),
      citedEntryIds: Value(citedEntryIds),
      stopped: Value(stopped),
      vendor: Value(vendor),
      model: Value(model),
      askedAt: Value(askedAt),
      attachments: Value(attachments),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      dislikeReasons: dislikeReasons == null && nullToAbsent
          ? const Value.absent()
          : Value(dislikeReasons),
      feedbackNote: feedbackNote == null && nullToAbsent
          ? const Value.absent()
          : Value(feedbackNote),
      ratedAt: ratedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(ratedAt),
      learnedRating: learnedRating == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedRating),
    );
  }

  factory ChatTurnRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatTurnRow(
      conversationId: serializer.fromJson<String>(json['conversationId']),
      seq: serializer.fromJson<int>(json['seq']),
      question: serializer.fromJson<String>(json['question']),
      answer: serializer.fromJson<String>(json['answer']),
      citedEntryIds: serializer.fromJson<List<String>>(json['citedEntryIds']),
      stopped: serializer.fromJson<bool>(json['stopped']),
      vendor: $ChatTurnsTable.$convertervendor.fromJson(
        serializer.fromJson<String>(json['vendor']),
      ),
      model: serializer.fromJson<String>(json['model']),
      askedAt: serializer.fromJson<DateTime>(json['askedAt']),
      attachments: serializer.fromJson<String>(json['attachments']),
      rating: $ChatTurnsTable.$converterratingn.fromJson(
        serializer.fromJson<String?>(json['rating']),
      ),
      dislikeReasons: serializer.fromJson<String?>(json['dislikeReasons']),
      feedbackNote: serializer.fromJson<String?>(json['feedbackNote']),
      ratedAt: serializer.fromJson<DateTime?>(json['ratedAt']),
      learnedRating: $ChatTurnsTable.$converterlearnedRatingn.fromJson(
        serializer.fromJson<String?>(json['learnedRating']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conversationId': serializer.toJson<String>(conversationId),
      'seq': serializer.toJson<int>(seq),
      'question': serializer.toJson<String>(question),
      'answer': serializer.toJson<String>(answer),
      'citedEntryIds': serializer.toJson<List<String>>(citedEntryIds),
      'stopped': serializer.toJson<bool>(stopped),
      'vendor': serializer.toJson<String>(
        $ChatTurnsTable.$convertervendor.toJson(vendor),
      ),
      'model': serializer.toJson<String>(model),
      'askedAt': serializer.toJson<DateTime>(askedAt),
      'attachments': serializer.toJson<String>(attachments),
      'rating': serializer.toJson<String?>(
        $ChatTurnsTable.$converterratingn.toJson(rating),
      ),
      'dislikeReasons': serializer.toJson<String?>(dislikeReasons),
      'feedbackNote': serializer.toJson<String?>(feedbackNote),
      'ratedAt': serializer.toJson<DateTime?>(ratedAt),
      'learnedRating': serializer.toJson<String?>(
        $ChatTurnsTable.$converterlearnedRatingn.toJson(learnedRating),
      ),
    };
  }

  ChatTurnRow copyWith({
    String? conversationId,
    int? seq,
    String? question,
    String? answer,
    List<String>? citedEntryIds,
    bool? stopped,
    ChatVendor? vendor,
    String? model,
    DateTime? askedAt,
    String? attachments,
    Value<AnswerRating?> rating = const Value.absent(),
    Value<String?> dislikeReasons = const Value.absent(),
    Value<String?> feedbackNote = const Value.absent(),
    Value<DateTime?> ratedAt = const Value.absent(),
    Value<AnswerRating?> learnedRating = const Value.absent(),
  }) => ChatTurnRow(
    conversationId: conversationId ?? this.conversationId,
    seq: seq ?? this.seq,
    question: question ?? this.question,
    answer: answer ?? this.answer,
    citedEntryIds: citedEntryIds ?? this.citedEntryIds,
    stopped: stopped ?? this.stopped,
    vendor: vendor ?? this.vendor,
    model: model ?? this.model,
    askedAt: askedAt ?? this.askedAt,
    attachments: attachments ?? this.attachments,
    rating: rating.present ? rating.value : this.rating,
    dislikeReasons: dislikeReasons.present
        ? dislikeReasons.value
        : this.dislikeReasons,
    feedbackNote: feedbackNote.present ? feedbackNote.value : this.feedbackNote,
    ratedAt: ratedAt.present ? ratedAt.value : this.ratedAt,
    learnedRating: learnedRating.present
        ? learnedRating.value
        : this.learnedRating,
  );
  ChatTurnRow copyWithCompanion(ChatTurnsCompanion data) {
    return ChatTurnRow(
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      seq: data.seq.present ? data.seq.value : this.seq,
      question: data.question.present ? data.question.value : this.question,
      answer: data.answer.present ? data.answer.value : this.answer,
      citedEntryIds: data.citedEntryIds.present
          ? data.citedEntryIds.value
          : this.citedEntryIds,
      stopped: data.stopped.present ? data.stopped.value : this.stopped,
      vendor: data.vendor.present ? data.vendor.value : this.vendor,
      model: data.model.present ? data.model.value : this.model,
      askedAt: data.askedAt.present ? data.askedAt.value : this.askedAt,
      attachments: data.attachments.present
          ? data.attachments.value
          : this.attachments,
      rating: data.rating.present ? data.rating.value : this.rating,
      dislikeReasons: data.dislikeReasons.present
          ? data.dislikeReasons.value
          : this.dislikeReasons,
      feedbackNote: data.feedbackNote.present
          ? data.feedbackNote.value
          : this.feedbackNote,
      ratedAt: data.ratedAt.present ? data.ratedAt.value : this.ratedAt,
      learnedRating: data.learnedRating.present
          ? data.learnedRating.value
          : this.learnedRating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatTurnRow(')
          ..write('conversationId: $conversationId, ')
          ..write('seq: $seq, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('citedEntryIds: $citedEntryIds, ')
          ..write('stopped: $stopped, ')
          ..write('vendor: $vendor, ')
          ..write('model: $model, ')
          ..write('askedAt: $askedAt, ')
          ..write('attachments: $attachments, ')
          ..write('rating: $rating, ')
          ..write('dislikeReasons: $dislikeReasons, ')
          ..write('feedbackNote: $feedbackNote, ')
          ..write('ratedAt: $ratedAt, ')
          ..write('learnedRating: $learnedRating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    conversationId,
    seq,
    question,
    answer,
    citedEntryIds,
    stopped,
    vendor,
    model,
    askedAt,
    attachments,
    rating,
    dislikeReasons,
    feedbackNote,
    ratedAt,
    learnedRating,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatTurnRow &&
          other.conversationId == this.conversationId &&
          other.seq == this.seq &&
          other.question == this.question &&
          other.answer == this.answer &&
          other.citedEntryIds == this.citedEntryIds &&
          other.stopped == this.stopped &&
          other.vendor == this.vendor &&
          other.model == this.model &&
          other.askedAt == this.askedAt &&
          other.attachments == this.attachments &&
          other.rating == this.rating &&
          other.dislikeReasons == this.dislikeReasons &&
          other.feedbackNote == this.feedbackNote &&
          other.ratedAt == this.ratedAt &&
          other.learnedRating == this.learnedRating);
}

class ChatTurnsCompanion extends UpdateCompanion<ChatTurnRow> {
  final Value<String> conversationId;
  final Value<int> seq;
  final Value<String> question;
  final Value<String> answer;
  final Value<List<String>> citedEntryIds;
  final Value<bool> stopped;
  final Value<ChatVendor> vendor;
  final Value<String> model;
  final Value<DateTime> askedAt;
  final Value<String> attachments;
  final Value<AnswerRating?> rating;
  final Value<String?> dislikeReasons;
  final Value<String?> feedbackNote;
  final Value<DateTime?> ratedAt;
  final Value<AnswerRating?> learnedRating;
  final Value<int> rowid;
  const ChatTurnsCompanion({
    this.conversationId = const Value.absent(),
    this.seq = const Value.absent(),
    this.question = const Value.absent(),
    this.answer = const Value.absent(),
    this.citedEntryIds = const Value.absent(),
    this.stopped = const Value.absent(),
    this.vendor = const Value.absent(),
    this.model = const Value.absent(),
    this.askedAt = const Value.absent(),
    this.attachments = const Value.absent(),
    this.rating = const Value.absent(),
    this.dislikeReasons = const Value.absent(),
    this.feedbackNote = const Value.absent(),
    this.ratedAt = const Value.absent(),
    this.learnedRating = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatTurnsCompanion.insert({
    required String conversationId,
    required int seq,
    required String question,
    required String answer,
    required List<String> citedEntryIds,
    this.stopped = const Value.absent(),
    required ChatVendor vendor,
    required String model,
    required DateTime askedAt,
    this.attachments = const Value.absent(),
    this.rating = const Value.absent(),
    this.dislikeReasons = const Value.absent(),
    this.feedbackNote = const Value.absent(),
    this.ratedAt = const Value.absent(),
    this.learnedRating = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : conversationId = Value(conversationId),
       seq = Value(seq),
       question = Value(question),
       answer = Value(answer),
       citedEntryIds = Value(citedEntryIds),
       vendor = Value(vendor),
       model = Value(model),
       askedAt = Value(askedAt);
  static Insertable<ChatTurnRow> custom({
    Expression<String>? conversationId,
    Expression<int>? seq,
    Expression<String>? question,
    Expression<String>? answer,
    Expression<String>? citedEntryIds,
    Expression<bool>? stopped,
    Expression<String>? vendor,
    Expression<String>? model,
    Expression<DateTime>? askedAt,
    Expression<String>? attachments,
    Expression<String>? rating,
    Expression<String>? dislikeReasons,
    Expression<String>? feedbackNote,
    Expression<DateTime>? ratedAt,
    Expression<String>? learnedRating,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conversationId != null) 'conversation_id': conversationId,
      if (seq != null) 'seq': seq,
      if (question != null) 'question': question,
      if (answer != null) 'answer': answer,
      if (citedEntryIds != null) 'cited_entry_ids': citedEntryIds,
      if (stopped != null) 'stopped': stopped,
      if (vendor != null) 'vendor': vendor,
      if (model != null) 'model': model,
      if (askedAt != null) 'asked_at': askedAt,
      if (attachments != null) 'attachments': attachments,
      if (rating != null) 'rating': rating,
      if (dislikeReasons != null) 'dislike_reasons': dislikeReasons,
      if (feedbackNote != null) 'feedback_note': feedbackNote,
      if (ratedAt != null) 'rated_at': ratedAt,
      if (learnedRating != null) 'learned_rating': learnedRating,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatTurnsCompanion copyWith({
    Value<String>? conversationId,
    Value<int>? seq,
    Value<String>? question,
    Value<String>? answer,
    Value<List<String>>? citedEntryIds,
    Value<bool>? stopped,
    Value<ChatVendor>? vendor,
    Value<String>? model,
    Value<DateTime>? askedAt,
    Value<String>? attachments,
    Value<AnswerRating?>? rating,
    Value<String?>? dislikeReasons,
    Value<String?>? feedbackNote,
    Value<DateTime?>? ratedAt,
    Value<AnswerRating?>? learnedRating,
    Value<int>? rowid,
  }) {
    return ChatTurnsCompanion(
      conversationId: conversationId ?? this.conversationId,
      seq: seq ?? this.seq,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      citedEntryIds: citedEntryIds ?? this.citedEntryIds,
      stopped: stopped ?? this.stopped,
      vendor: vendor ?? this.vendor,
      model: model ?? this.model,
      askedAt: askedAt ?? this.askedAt,
      attachments: attachments ?? this.attachments,
      rating: rating ?? this.rating,
      dislikeReasons: dislikeReasons ?? this.dislikeReasons,
      feedbackNote: feedbackNote ?? this.feedbackNote,
      ratedAt: ratedAt ?? this.ratedAt,
      learnedRating: learnedRating ?? this.learnedRating,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (citedEntryIds.present) {
      map['cited_entry_ids'] = Variable<String>(
        $ChatTurnsTable.$convertercitedEntryIds.toSql(citedEntryIds.value),
      );
    }
    if (stopped.present) {
      map['stopped'] = Variable<bool>(stopped.value);
    }
    if (vendor.present) {
      map['vendor'] = Variable<String>(
        $ChatTurnsTable.$convertervendor.toSql(vendor.value),
      );
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (askedAt.present) {
      map['asked_at'] = Variable<DateTime>(askedAt.value);
    }
    if (attachments.present) {
      map['attachments'] = Variable<String>(attachments.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(
        $ChatTurnsTable.$converterratingn.toSql(rating.value),
      );
    }
    if (dislikeReasons.present) {
      map['dislike_reasons'] = Variable<String>(dislikeReasons.value);
    }
    if (feedbackNote.present) {
      map['feedback_note'] = Variable<String>(feedbackNote.value);
    }
    if (ratedAt.present) {
      map['rated_at'] = Variable<DateTime>(ratedAt.value);
    }
    if (learnedRating.present) {
      map['learned_rating'] = Variable<String>(
        $ChatTurnsTable.$converterlearnedRatingn.toSql(learnedRating.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatTurnsCompanion(')
          ..write('conversationId: $conversationId, ')
          ..write('seq: $seq, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('citedEntryIds: $citedEntryIds, ')
          ..write('stopped: $stopped, ')
          ..write('vendor: $vendor, ')
          ..write('model: $model, ')
          ..write('askedAt: $askedAt, ')
          ..write('attachments: $attachments, ')
          ..write('rating: $rating, ')
          ..write('dislikeReasons: $dislikeReasons, ')
          ..write('feedbackNote: $feedbackNote, ')
          ..write('ratedAt: $ratedAt, ')
          ..write('learnedRating: $learnedRating, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatUsageRowsTable extends ChatUsageRows
    with TableInfo<$ChatUsageRowsTable, ChatUsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatUsageRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionKeyMeta = const VerificationMeta(
    'questionKey',
  );
  @override
  late final GeneratedColumn<String> questionKey = GeneratedColumn<String>(
    'question_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ChatVendor, String> vendor =
      GeneratedColumn<String>(
        'vendor',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ChatVendor>($ChatUsageRowsTable.$convertervendor);
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fastModeMeta = const VerificationMeta(
    'fastMode',
  );
  @override
  late final GeneratedColumn<bool> fastMode = GeneratedColumn<bool>(
    'fast_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fast_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ChatUsagePurpose, String>
  purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ChatUsagePurpose>($ChatUsageRowsTable.$converterpurpose);
  static const VerificationMeta _roundMeta = const VerificationMeta('round');
  @override
  late final GeneratedColumn<int> round = GeneratedColumn<int>(
    'round',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _temporaryMeta = const VerificationMeta(
    'temporary',
  );
  @override
  late final GeneratedColumn<bool> temporary = GeneratedColumn<bool>(
    'temporary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("temporary" IN (0, 1))',
    ),
  );
  static const VerificationMeta _inputTokensMeta = const VerificationMeta(
    'inputTokens',
  );
  @override
  late final GeneratedColumn<int> inputTokens = GeneratedColumn<int>(
    'input_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputTokensMeta = const VerificationMeta(
    'outputTokens',
  );
  @override
  late final GeneratedColumn<int> outputTokens = GeneratedColumn<int>(
    'output_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cacheReadTokensMeta = const VerificationMeta(
    'cacheReadTokens',
  );
  @override
  late final GeneratedColumn<int> cacheReadTokens = GeneratedColumn<int>(
    'cache_read_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cacheWriteTokensMeta = const VerificationMeta(
    'cacheWriteTokens',
  );
  @override
  late final GeneratedColumn<int> cacheWriteTokens = GeneratedColumn<int>(
    'cache_write_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasoningTokensMeta = const VerificationMeta(
    'reasoningTokens',
  );
  @override
  late final GeneratedColumn<int> reasoningTokens = GeneratedColumn<int>(
    'reasoning_tokens',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wikiIndexNotesMeta = const VerificationMeta(
    'wikiIndexNotes',
  );
  @override
  late final GeneratedColumn<int> wikiIndexNotes = GeneratedColumn<int>(
    'wiki_index_notes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wikiIndexCharsMeta = const VerificationMeta(
    'wikiIndexChars',
  );
  @override
  late final GeneratedColumn<int> wikiIndexChars = GeneratedColumn<int>(
    'wiki_index_chars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _readWikiCallsMeta = const VerificationMeta(
    'readWikiCalls',
  );
  @override
  late final GeneratedColumn<int> readWikiCalls = GeneratedColumn<int>(
    'read_wiki_calls',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    questionKey,
    vendor,
    model,
    fastMode,
    purpose,
    round,
    temporary,
    inputTokens,
    outputTokens,
    cacheReadTokens,
    cacheWriteTokens,
    reasoningTokens,
    wikiIndexNotes,
    wikiIndexChars,
    readWikiCalls,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_usage';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatUsageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('question_key')) {
      context.handle(
        _questionKeyMeta,
        questionKey.isAcceptableOrUnknown(
          data['question_key']!,
          _questionKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionKeyMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('fast_mode')) {
      context.handle(
        _fastModeMeta,
        fastMode.isAcceptableOrUnknown(data['fast_mode']!, _fastModeMeta),
      );
    }
    if (data.containsKey('round')) {
      context.handle(
        _roundMeta,
        round.isAcceptableOrUnknown(data['round']!, _roundMeta),
      );
    } else if (isInserting) {
      context.missing(_roundMeta);
    }
    if (data.containsKey('temporary')) {
      context.handle(
        _temporaryMeta,
        temporary.isAcceptableOrUnknown(data['temporary']!, _temporaryMeta),
      );
    } else if (isInserting) {
      context.missing(_temporaryMeta);
    }
    if (data.containsKey('input_tokens')) {
      context.handle(
        _inputTokensMeta,
        inputTokens.isAcceptableOrUnknown(
          data['input_tokens']!,
          _inputTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inputTokensMeta);
    }
    if (data.containsKey('output_tokens')) {
      context.handle(
        _outputTokensMeta,
        outputTokens.isAcceptableOrUnknown(
          data['output_tokens']!,
          _outputTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outputTokensMeta);
    }
    if (data.containsKey('cache_read_tokens')) {
      context.handle(
        _cacheReadTokensMeta,
        cacheReadTokens.isAcceptableOrUnknown(
          data['cache_read_tokens']!,
          _cacheReadTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cacheReadTokensMeta);
    }
    if (data.containsKey('cache_write_tokens')) {
      context.handle(
        _cacheWriteTokensMeta,
        cacheWriteTokens.isAcceptableOrUnknown(
          data['cache_write_tokens']!,
          _cacheWriteTokensMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cacheWriteTokensMeta);
    }
    if (data.containsKey('reasoning_tokens')) {
      context.handle(
        _reasoningTokensMeta,
        reasoningTokens.isAcceptableOrUnknown(
          data['reasoning_tokens']!,
          _reasoningTokensMeta,
        ),
      );
    }
    if (data.containsKey('wiki_index_notes')) {
      context.handle(
        _wikiIndexNotesMeta,
        wikiIndexNotes.isAcceptableOrUnknown(
          data['wiki_index_notes']!,
          _wikiIndexNotesMeta,
        ),
      );
    }
    if (data.containsKey('wiki_index_chars')) {
      context.handle(
        _wikiIndexCharsMeta,
        wikiIndexChars.isAcceptableOrUnknown(
          data['wiki_index_chars']!,
          _wikiIndexCharsMeta,
        ),
      );
    }
    if (data.containsKey('read_wiki_calls')) {
      context.handle(
        _readWikiCallsMeta,
        readWikiCalls.isAcceptableOrUnknown(
          data['read_wiki_calls']!,
          _readWikiCallsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatUsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatUsageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      questionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_key'],
      )!,
      vendor: $ChatUsageRowsTable.$convertervendor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}vendor'],
        )!,
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      fastMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fast_mode'],
      )!,
      purpose: $ChatUsageRowsTable.$converterpurpose.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}purpose'],
        )!,
      ),
      round: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round'],
      )!,
      temporary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}temporary'],
      )!,
      inputTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}input_tokens'],
      )!,
      outputTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}output_tokens'],
      )!,
      cacheReadTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cache_read_tokens'],
      )!,
      cacheWriteTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cache_write_tokens'],
      )!,
      reasoningTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reasoning_tokens'],
      ),
      wikiIndexNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wiki_index_notes'],
      )!,
      wikiIndexChars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wiki_index_chars'],
      )!,
      readWikiCalls: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_wiki_calls'],
      )!,
    );
  }

  @override
  $ChatUsageRowsTable createAlias(String alias) {
    return $ChatUsageRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ChatVendor, String, String> $convertervendor =
      const EnumNameConverter<ChatVendor>(ChatVendor.values);
  static JsonTypeConverter2<ChatUsagePurpose, String, String>
  $converterpurpose = const EnumNameConverter<ChatUsagePurpose>(
    ChatUsagePurpose.values,
  );
}

class ChatUsageRow extends DataClass implements Insertable<ChatUsageRow> {
  final int id;
  final DateTime at;
  final String questionKey;
  final ChatVendor vendor;
  final String model;
  final bool fastMode;
  final ChatUsagePurpose purpose;
  final int round;
  final bool temporary;
  final int inputTokens;
  final int outputTokens;
  final int cacheReadTokens;
  final int cacheWriteTokens;
  final int? reasoningTokens;
  final int wikiIndexNotes;
  final int wikiIndexChars;
  final int readWikiCalls;
  const ChatUsageRow({
    required this.id,
    required this.at,
    required this.questionKey,
    required this.vendor,
    required this.model,
    required this.fastMode,
    required this.purpose,
    required this.round,
    required this.temporary,
    required this.inputTokens,
    required this.outputTokens,
    required this.cacheReadTokens,
    required this.cacheWriteTokens,
    this.reasoningTokens,
    required this.wikiIndexNotes,
    required this.wikiIndexChars,
    required this.readWikiCalls,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['question_key'] = Variable<String>(questionKey);
    {
      map['vendor'] = Variable<String>(
        $ChatUsageRowsTable.$convertervendor.toSql(vendor),
      );
    }
    map['model'] = Variable<String>(model);
    map['fast_mode'] = Variable<bool>(fastMode);
    {
      map['purpose'] = Variable<String>(
        $ChatUsageRowsTable.$converterpurpose.toSql(purpose),
      );
    }
    map['round'] = Variable<int>(round);
    map['temporary'] = Variable<bool>(temporary);
    map['input_tokens'] = Variable<int>(inputTokens);
    map['output_tokens'] = Variable<int>(outputTokens);
    map['cache_read_tokens'] = Variable<int>(cacheReadTokens);
    map['cache_write_tokens'] = Variable<int>(cacheWriteTokens);
    if (!nullToAbsent || reasoningTokens != null) {
      map['reasoning_tokens'] = Variable<int>(reasoningTokens);
    }
    map['wiki_index_notes'] = Variable<int>(wikiIndexNotes);
    map['wiki_index_chars'] = Variable<int>(wikiIndexChars);
    map['read_wiki_calls'] = Variable<int>(readWikiCalls);
    return map;
  }

  ChatUsageRowsCompanion toCompanion(bool nullToAbsent) {
    return ChatUsageRowsCompanion(
      id: Value(id),
      at: Value(at),
      questionKey: Value(questionKey),
      vendor: Value(vendor),
      model: Value(model),
      fastMode: Value(fastMode),
      purpose: Value(purpose),
      round: Value(round),
      temporary: Value(temporary),
      inputTokens: Value(inputTokens),
      outputTokens: Value(outputTokens),
      cacheReadTokens: Value(cacheReadTokens),
      cacheWriteTokens: Value(cacheWriteTokens),
      reasoningTokens: reasoningTokens == null && nullToAbsent
          ? const Value.absent()
          : Value(reasoningTokens),
      wikiIndexNotes: Value(wikiIndexNotes),
      wikiIndexChars: Value(wikiIndexChars),
      readWikiCalls: Value(readWikiCalls),
    );
  }

  factory ChatUsageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatUsageRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      questionKey: serializer.fromJson<String>(json['questionKey']),
      vendor: $ChatUsageRowsTable.$convertervendor.fromJson(
        serializer.fromJson<String>(json['vendor']),
      ),
      model: serializer.fromJson<String>(json['model']),
      fastMode: serializer.fromJson<bool>(json['fastMode']),
      purpose: $ChatUsageRowsTable.$converterpurpose.fromJson(
        serializer.fromJson<String>(json['purpose']),
      ),
      round: serializer.fromJson<int>(json['round']),
      temporary: serializer.fromJson<bool>(json['temporary']),
      inputTokens: serializer.fromJson<int>(json['inputTokens']),
      outputTokens: serializer.fromJson<int>(json['outputTokens']),
      cacheReadTokens: serializer.fromJson<int>(json['cacheReadTokens']),
      cacheWriteTokens: serializer.fromJson<int>(json['cacheWriteTokens']),
      reasoningTokens: serializer.fromJson<int?>(json['reasoningTokens']),
      wikiIndexNotes: serializer.fromJson<int>(json['wikiIndexNotes']),
      wikiIndexChars: serializer.fromJson<int>(json['wikiIndexChars']),
      readWikiCalls: serializer.fromJson<int>(json['readWikiCalls']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'questionKey': serializer.toJson<String>(questionKey),
      'vendor': serializer.toJson<String>(
        $ChatUsageRowsTable.$convertervendor.toJson(vendor),
      ),
      'model': serializer.toJson<String>(model),
      'fastMode': serializer.toJson<bool>(fastMode),
      'purpose': serializer.toJson<String>(
        $ChatUsageRowsTable.$converterpurpose.toJson(purpose),
      ),
      'round': serializer.toJson<int>(round),
      'temporary': serializer.toJson<bool>(temporary),
      'inputTokens': serializer.toJson<int>(inputTokens),
      'outputTokens': serializer.toJson<int>(outputTokens),
      'cacheReadTokens': serializer.toJson<int>(cacheReadTokens),
      'cacheWriteTokens': serializer.toJson<int>(cacheWriteTokens),
      'reasoningTokens': serializer.toJson<int?>(reasoningTokens),
      'wikiIndexNotes': serializer.toJson<int>(wikiIndexNotes),
      'wikiIndexChars': serializer.toJson<int>(wikiIndexChars),
      'readWikiCalls': serializer.toJson<int>(readWikiCalls),
    };
  }

  ChatUsageRow copyWith({
    int? id,
    DateTime? at,
    String? questionKey,
    ChatVendor? vendor,
    String? model,
    bool? fastMode,
    ChatUsagePurpose? purpose,
    int? round,
    bool? temporary,
    int? inputTokens,
    int? outputTokens,
    int? cacheReadTokens,
    int? cacheWriteTokens,
    Value<int?> reasoningTokens = const Value.absent(),
    int? wikiIndexNotes,
    int? wikiIndexChars,
    int? readWikiCalls,
  }) => ChatUsageRow(
    id: id ?? this.id,
    at: at ?? this.at,
    questionKey: questionKey ?? this.questionKey,
    vendor: vendor ?? this.vendor,
    model: model ?? this.model,
    fastMode: fastMode ?? this.fastMode,
    purpose: purpose ?? this.purpose,
    round: round ?? this.round,
    temporary: temporary ?? this.temporary,
    inputTokens: inputTokens ?? this.inputTokens,
    outputTokens: outputTokens ?? this.outputTokens,
    cacheReadTokens: cacheReadTokens ?? this.cacheReadTokens,
    cacheWriteTokens: cacheWriteTokens ?? this.cacheWriteTokens,
    reasoningTokens: reasoningTokens.present
        ? reasoningTokens.value
        : this.reasoningTokens,
    wikiIndexNotes: wikiIndexNotes ?? this.wikiIndexNotes,
    wikiIndexChars: wikiIndexChars ?? this.wikiIndexChars,
    readWikiCalls: readWikiCalls ?? this.readWikiCalls,
  );
  ChatUsageRow copyWithCompanion(ChatUsageRowsCompanion data) {
    return ChatUsageRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      questionKey: data.questionKey.present
          ? data.questionKey.value
          : this.questionKey,
      vendor: data.vendor.present ? data.vendor.value : this.vendor,
      model: data.model.present ? data.model.value : this.model,
      fastMode: data.fastMode.present ? data.fastMode.value : this.fastMode,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      round: data.round.present ? data.round.value : this.round,
      temporary: data.temporary.present ? data.temporary.value : this.temporary,
      inputTokens: data.inputTokens.present
          ? data.inputTokens.value
          : this.inputTokens,
      outputTokens: data.outputTokens.present
          ? data.outputTokens.value
          : this.outputTokens,
      cacheReadTokens: data.cacheReadTokens.present
          ? data.cacheReadTokens.value
          : this.cacheReadTokens,
      cacheWriteTokens: data.cacheWriteTokens.present
          ? data.cacheWriteTokens.value
          : this.cacheWriteTokens,
      reasoningTokens: data.reasoningTokens.present
          ? data.reasoningTokens.value
          : this.reasoningTokens,
      wikiIndexNotes: data.wikiIndexNotes.present
          ? data.wikiIndexNotes.value
          : this.wikiIndexNotes,
      wikiIndexChars: data.wikiIndexChars.present
          ? data.wikiIndexChars.value
          : this.wikiIndexChars,
      readWikiCalls: data.readWikiCalls.present
          ? data.readWikiCalls.value
          : this.readWikiCalls,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatUsageRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('questionKey: $questionKey, ')
          ..write('vendor: $vendor, ')
          ..write('model: $model, ')
          ..write('fastMode: $fastMode, ')
          ..write('purpose: $purpose, ')
          ..write('round: $round, ')
          ..write('temporary: $temporary, ')
          ..write('inputTokens: $inputTokens, ')
          ..write('outputTokens: $outputTokens, ')
          ..write('cacheReadTokens: $cacheReadTokens, ')
          ..write('cacheWriteTokens: $cacheWriteTokens, ')
          ..write('reasoningTokens: $reasoningTokens, ')
          ..write('wikiIndexNotes: $wikiIndexNotes, ')
          ..write('wikiIndexChars: $wikiIndexChars, ')
          ..write('readWikiCalls: $readWikiCalls')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    at,
    questionKey,
    vendor,
    model,
    fastMode,
    purpose,
    round,
    temporary,
    inputTokens,
    outputTokens,
    cacheReadTokens,
    cacheWriteTokens,
    reasoningTokens,
    wikiIndexNotes,
    wikiIndexChars,
    readWikiCalls,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatUsageRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.questionKey == this.questionKey &&
          other.vendor == this.vendor &&
          other.model == this.model &&
          other.fastMode == this.fastMode &&
          other.purpose == this.purpose &&
          other.round == this.round &&
          other.temporary == this.temporary &&
          other.inputTokens == this.inputTokens &&
          other.outputTokens == this.outputTokens &&
          other.cacheReadTokens == this.cacheReadTokens &&
          other.cacheWriteTokens == this.cacheWriteTokens &&
          other.reasoningTokens == this.reasoningTokens &&
          other.wikiIndexNotes == this.wikiIndexNotes &&
          other.wikiIndexChars == this.wikiIndexChars &&
          other.readWikiCalls == this.readWikiCalls);
}

class ChatUsageRowsCompanion extends UpdateCompanion<ChatUsageRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> questionKey;
  final Value<ChatVendor> vendor;
  final Value<String> model;
  final Value<bool> fastMode;
  final Value<ChatUsagePurpose> purpose;
  final Value<int> round;
  final Value<bool> temporary;
  final Value<int> inputTokens;
  final Value<int> outputTokens;
  final Value<int> cacheReadTokens;
  final Value<int> cacheWriteTokens;
  final Value<int?> reasoningTokens;
  final Value<int> wikiIndexNotes;
  final Value<int> wikiIndexChars;
  final Value<int> readWikiCalls;
  const ChatUsageRowsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.questionKey = const Value.absent(),
    this.vendor = const Value.absent(),
    this.model = const Value.absent(),
    this.fastMode = const Value.absent(),
    this.purpose = const Value.absent(),
    this.round = const Value.absent(),
    this.temporary = const Value.absent(),
    this.inputTokens = const Value.absent(),
    this.outputTokens = const Value.absent(),
    this.cacheReadTokens = const Value.absent(),
    this.cacheWriteTokens = const Value.absent(),
    this.reasoningTokens = const Value.absent(),
    this.wikiIndexNotes = const Value.absent(),
    this.wikiIndexChars = const Value.absent(),
    this.readWikiCalls = const Value.absent(),
  });
  ChatUsageRowsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String questionKey,
    required ChatVendor vendor,
    required String model,
    this.fastMode = const Value.absent(),
    required ChatUsagePurpose purpose,
    required int round,
    required bool temporary,
    required int inputTokens,
    required int outputTokens,
    required int cacheReadTokens,
    required int cacheWriteTokens,
    this.reasoningTokens = const Value.absent(),
    this.wikiIndexNotes = const Value.absent(),
    this.wikiIndexChars = const Value.absent(),
    this.readWikiCalls = const Value.absent(),
  }) : at = Value(at),
       questionKey = Value(questionKey),
       vendor = Value(vendor),
       model = Value(model),
       purpose = Value(purpose),
       round = Value(round),
       temporary = Value(temporary),
       inputTokens = Value(inputTokens),
       outputTokens = Value(outputTokens),
       cacheReadTokens = Value(cacheReadTokens),
       cacheWriteTokens = Value(cacheWriteTokens);
  static Insertable<ChatUsageRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? questionKey,
    Expression<String>? vendor,
    Expression<String>? model,
    Expression<bool>? fastMode,
    Expression<String>? purpose,
    Expression<int>? round,
    Expression<bool>? temporary,
    Expression<int>? inputTokens,
    Expression<int>? outputTokens,
    Expression<int>? cacheReadTokens,
    Expression<int>? cacheWriteTokens,
    Expression<int>? reasoningTokens,
    Expression<int>? wikiIndexNotes,
    Expression<int>? wikiIndexChars,
    Expression<int>? readWikiCalls,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (questionKey != null) 'question_key': questionKey,
      if (vendor != null) 'vendor': vendor,
      if (model != null) 'model': model,
      if (fastMode != null) 'fast_mode': fastMode,
      if (purpose != null) 'purpose': purpose,
      if (round != null) 'round': round,
      if (temporary != null) 'temporary': temporary,
      if (inputTokens != null) 'input_tokens': inputTokens,
      if (outputTokens != null) 'output_tokens': outputTokens,
      if (cacheReadTokens != null) 'cache_read_tokens': cacheReadTokens,
      if (cacheWriteTokens != null) 'cache_write_tokens': cacheWriteTokens,
      if (reasoningTokens != null) 'reasoning_tokens': reasoningTokens,
      if (wikiIndexNotes != null) 'wiki_index_notes': wikiIndexNotes,
      if (wikiIndexChars != null) 'wiki_index_chars': wikiIndexChars,
      if (readWikiCalls != null) 'read_wiki_calls': readWikiCalls,
    });
  }

  ChatUsageRowsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? questionKey,
    Value<ChatVendor>? vendor,
    Value<String>? model,
    Value<bool>? fastMode,
    Value<ChatUsagePurpose>? purpose,
    Value<int>? round,
    Value<bool>? temporary,
    Value<int>? inputTokens,
    Value<int>? outputTokens,
    Value<int>? cacheReadTokens,
    Value<int>? cacheWriteTokens,
    Value<int?>? reasoningTokens,
    Value<int>? wikiIndexNotes,
    Value<int>? wikiIndexChars,
    Value<int>? readWikiCalls,
  }) {
    return ChatUsageRowsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      questionKey: questionKey ?? this.questionKey,
      vendor: vendor ?? this.vendor,
      model: model ?? this.model,
      fastMode: fastMode ?? this.fastMode,
      purpose: purpose ?? this.purpose,
      round: round ?? this.round,
      temporary: temporary ?? this.temporary,
      inputTokens: inputTokens ?? this.inputTokens,
      outputTokens: outputTokens ?? this.outputTokens,
      cacheReadTokens: cacheReadTokens ?? this.cacheReadTokens,
      cacheWriteTokens: cacheWriteTokens ?? this.cacheWriteTokens,
      reasoningTokens: reasoningTokens ?? this.reasoningTokens,
      wikiIndexNotes: wikiIndexNotes ?? this.wikiIndexNotes,
      wikiIndexChars: wikiIndexChars ?? this.wikiIndexChars,
      readWikiCalls: readWikiCalls ?? this.readWikiCalls,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (questionKey.present) {
      map['question_key'] = Variable<String>(questionKey.value);
    }
    if (vendor.present) {
      map['vendor'] = Variable<String>(
        $ChatUsageRowsTable.$convertervendor.toSql(vendor.value),
      );
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (fastMode.present) {
      map['fast_mode'] = Variable<bool>(fastMode.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(
        $ChatUsageRowsTable.$converterpurpose.toSql(purpose.value),
      );
    }
    if (round.present) {
      map['round'] = Variable<int>(round.value);
    }
    if (temporary.present) {
      map['temporary'] = Variable<bool>(temporary.value);
    }
    if (inputTokens.present) {
      map['input_tokens'] = Variable<int>(inputTokens.value);
    }
    if (outputTokens.present) {
      map['output_tokens'] = Variable<int>(outputTokens.value);
    }
    if (cacheReadTokens.present) {
      map['cache_read_tokens'] = Variable<int>(cacheReadTokens.value);
    }
    if (cacheWriteTokens.present) {
      map['cache_write_tokens'] = Variable<int>(cacheWriteTokens.value);
    }
    if (reasoningTokens.present) {
      map['reasoning_tokens'] = Variable<int>(reasoningTokens.value);
    }
    if (wikiIndexNotes.present) {
      map['wiki_index_notes'] = Variable<int>(wikiIndexNotes.value);
    }
    if (wikiIndexChars.present) {
      map['wiki_index_chars'] = Variable<int>(wikiIndexChars.value);
    }
    if (readWikiCalls.present) {
      map['read_wiki_calls'] = Variable<int>(readWikiCalls.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatUsageRowsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('questionKey: $questionKey, ')
          ..write('vendor: $vendor, ')
          ..write('model: $model, ')
          ..write('fastMode: $fastMode, ')
          ..write('purpose: $purpose, ')
          ..write('round: $round, ')
          ..write('temporary: $temporary, ')
          ..write('inputTokens: $inputTokens, ')
          ..write('outputTokens: $outputTokens, ')
          ..write('cacheReadTokens: $cacheReadTokens, ')
          ..write('cacheWriteTokens: $cacheWriteTokens, ')
          ..write('reasoningTokens: $reasoningTokens, ')
          ..write('wikiIndexNotes: $wikiIndexNotes, ')
          ..write('wikiIndexChars: $wikiIndexChars, ')
          ..write('readWikiCalls: $readWikiCalls')
          ..write(')'))
        .toString();
  }
}

class $WikiNotesTable extends WikiNotes
    with TableInfo<$WikiNotesTable, WikiNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WikiNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceConversationIdMeta =
      const VerificationMeta('sourceConversationId');
  @override
  late final GeneratedColumn<String> sourceConversationId =
      GeneratedColumn<String>(
        'source_conversation_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES conversations (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autoMemoryMeta = const VerificationMeta(
    'autoMemory',
  );
  @override
  late final GeneratedColumn<bool> autoMemory = GeneratedColumn<bool>(
    'auto_memory',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_memory" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<WikiNoteKind?, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<WikiNoteKind?>($WikiNotesTable.$converterkindn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    summary,
    body,
    sourceConversationId,
    createdAt,
    updatedAt,
    autoMemory,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wiki_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<WikiNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('source_conversation_id')) {
      context.handle(
        _sourceConversationIdMeta,
        sourceConversationId.isAcceptableOrUnknown(
          data['source_conversation_id']!,
          _sourceConversationIdMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('auto_memory')) {
      context.handle(
        _autoMemoryMeta,
        autoMemory.isAcceptableOrUnknown(data['auto_memory']!, _autoMemoryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WikiNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WikiNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      sourceConversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_conversation_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      autoMemory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_memory'],
      ),
      kind: $WikiNotesTable.$converterkindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        ),
      ),
    );
  }

  @override
  $WikiNotesTable createAlias(String alias) {
    return $WikiNotesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WikiNoteKind, String, String> $converterkind =
      const EnumNameConverter<WikiNoteKind>(WikiNoteKind.values);
  static JsonTypeConverter2<WikiNoteKind?, String?, String?> $converterkindn =
      JsonTypeConverter2.asNullable($converterkind);
}

class WikiNoteRow extends DataClass implements Insertable<WikiNoteRow> {
  final int id;
  final String title;
  final String summary;
  final String body;
  final String? sourceConversationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 대화 자동 기억이 만든 메모(v4). null 은 false — 예전 백업에는 열이 없다.
  final bool? autoMemory;

  /// 메모 종류(v5). null 은 보통 메모 — 예전 백업에는 열이 없다. '내 취향' 프로필([WikiNoteKind.tasteProfile])은
  /// 하나만 두고 목록 맨 위에 고정한다.
  final WikiNoteKind? kind;
  const WikiNoteRow({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    this.sourceConversationId,
    required this.createdAt,
    required this.updatedAt,
    this.autoMemory,
    this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || sourceConversationId != null) {
      map['source_conversation_id'] = Variable<String>(sourceConversationId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || autoMemory != null) {
      map['auto_memory'] = Variable<bool>(autoMemory);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(
        $WikiNotesTable.$converterkindn.toSql(kind),
      );
    }
    return map;
  }

  WikiNotesCompanion toCompanion(bool nullToAbsent) {
    return WikiNotesCompanion(
      id: Value(id),
      title: Value(title),
      summary: Value(summary),
      body: Value(body),
      sourceConversationId: sourceConversationId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceConversationId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      autoMemory: autoMemory == null && nullToAbsent
          ? const Value.absent()
          : Value(autoMemory),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
    );
  }

  factory WikiNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WikiNoteRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      body: serializer.fromJson<String>(json['body']),
      sourceConversationId: serializer.fromJson<String?>(
        json['sourceConversationId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      autoMemory: serializer.fromJson<bool?>(json['autoMemory']),
      kind: $WikiNotesTable.$converterkindn.fromJson(
        serializer.fromJson<String?>(json['kind']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'body': serializer.toJson<String>(body),
      'sourceConversationId': serializer.toJson<String?>(sourceConversationId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'autoMemory': serializer.toJson<bool?>(autoMemory),
      'kind': serializer.toJson<String?>(
        $WikiNotesTable.$converterkindn.toJson(kind),
      ),
    };
  }

  WikiNoteRow copyWith({
    int? id,
    String? title,
    String? summary,
    String? body,
    Value<String?> sourceConversationId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<bool?> autoMemory = const Value.absent(),
    Value<WikiNoteKind?> kind = const Value.absent(),
  }) => WikiNoteRow(
    id: id ?? this.id,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    body: body ?? this.body,
    sourceConversationId: sourceConversationId.present
        ? sourceConversationId.value
        : this.sourceConversationId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    autoMemory: autoMemory.present ? autoMemory.value : this.autoMemory,
    kind: kind.present ? kind.value : this.kind,
  );
  WikiNoteRow copyWithCompanion(WikiNotesCompanion data) {
    return WikiNoteRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      body: data.body.present ? data.body.value : this.body,
      sourceConversationId: data.sourceConversationId.present
          ? data.sourceConversationId.value
          : this.sourceConversationId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      autoMemory: data.autoMemory.present
          ? data.autoMemory.value
          : this.autoMemory,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WikiNoteRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('sourceConversationId: $sourceConversationId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('autoMemory: $autoMemory, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    summary,
    body,
    sourceConversationId,
    createdAt,
    updatedAt,
    autoMemory,
    kind,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WikiNoteRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.body == this.body &&
          other.sourceConversationId == this.sourceConversationId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.autoMemory == this.autoMemory &&
          other.kind == this.kind);
}

class WikiNotesCompanion extends UpdateCompanion<WikiNoteRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> body;
  final Value<String?> sourceConversationId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool?> autoMemory;
  final Value<WikiNoteKind?> kind;
  const WikiNotesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.body = const Value.absent(),
    this.sourceConversationId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.autoMemory = const Value.absent(),
    this.kind = const Value.absent(),
  });
  WikiNotesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String summary,
    required String body,
    this.sourceConversationId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.autoMemory = const Value.absent(),
    this.kind = const Value.absent(),
  }) : title = Value(title),
       summary = Value(summary),
       body = Value(body),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WikiNoteRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? body,
    Expression<String>? sourceConversationId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? autoMemory,
    Expression<String>? kind,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (body != null) 'body': body,
      if (sourceConversationId != null)
        'source_conversation_id': sourceConversationId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (autoMemory != null) 'auto_memory': autoMemory,
      if (kind != null) 'kind': kind,
    });
  }

  WikiNotesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? body,
    Value<String?>? sourceConversationId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool?>? autoMemory,
    Value<WikiNoteKind?>? kind,
  }) {
    return WikiNotesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      body: body ?? this.body,
      sourceConversationId: sourceConversationId ?? this.sourceConversationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      autoMemory: autoMemory ?? this.autoMemory,
      kind: kind ?? this.kind,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (sourceConversationId.present) {
      map['source_conversation_id'] = Variable<String>(
        sourceConversationId.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (autoMemory.present) {
      map['auto_memory'] = Variable<bool>(autoMemory.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $WikiNotesTable.$converterkindn.toSql(kind.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WikiNotesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('sourceConversationId: $sourceConversationId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('autoMemory: $autoMemory, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }
}

class $PersonaTraitsTable extends PersonaTraits
    with TableInfo<$PersonaTraitsTable, PersonaTraitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonaTraitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PersonaCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<PersonaCategory>($PersonaTraitsTable.$convertercategory);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strengthMeta = const VerificationMeta(
    'strength',
  );
  @override
  late final GeneratedColumn<int> strength = GeneratedColumn<int>(
    'strength',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _evidenceCountMeta = const VerificationMeta(
    'evidenceCount',
  );
  @override
  late final GeneratedColumn<int> evidenceCount = GeneratedColumn<int>(
    'evidence_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSeenAt = GeneratedColumn<DateTime>(
    'last_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    body,
    strength,
    evidenceCount,
    createdAt,
    lastSeenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'persona_traits';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonaTraitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('strength')) {
      context.handle(
        _strengthMeta,
        strength.isAcceptableOrUnknown(data['strength']!, _strengthMeta),
      );
    } else if (isInserting) {
      context.missing(_strengthMeta);
    }
    if (data.containsKey('evidence_count')) {
      context.handle(
        _evidenceCountMeta,
        evidenceCount.isAcceptableOrUnknown(
          data['evidence_count']!,
          _evidenceCountMeta,
        ),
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
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonaTraitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonaTraitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: $PersonaTraitsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      strength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}strength'],
      )!,
      evidenceCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evidence_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_seen_at'],
      )!,
    );
  }

  @override
  $PersonaTraitsTable createAlias(String alias) {
    return $PersonaTraitsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PersonaCategory, String, String>
  $convertercategory = const EnumNameConverter<PersonaCategory>(
    PersonaCategory.values,
  );
}

class PersonaTraitRow extends DataClass implements Insertable<PersonaTraitRow> {
  final int id;
  final PersonaCategory category;
  final String body;
  final int strength;
  final int evidenceCount;
  final DateTime createdAt;
  final DateTime lastSeenAt;
  const PersonaTraitRow({
    required this.id,
    required this.category,
    required this.body,
    required this.strength,
    required this.evidenceCount,
    required this.createdAt,
    required this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['category'] = Variable<String>(
        $PersonaTraitsTable.$convertercategory.toSql(category),
      );
    }
    map['body'] = Variable<String>(body);
    map['strength'] = Variable<int>(strength);
    map['evidence_count'] = Variable<int>(evidenceCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['last_seen_at'] = Variable<DateTime>(lastSeenAt);
    return map;
  }

  PersonaTraitsCompanion toCompanion(bool nullToAbsent) {
    return PersonaTraitsCompanion(
      id: Value(id),
      category: Value(category),
      body: Value(body),
      strength: Value(strength),
      evidenceCount: Value(evidenceCount),
      createdAt: Value(createdAt),
      lastSeenAt: Value(lastSeenAt),
    );
  }

  factory PersonaTraitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonaTraitRow(
      id: serializer.fromJson<int>(json['id']),
      category: $PersonaTraitsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      body: serializer.fromJson<String>(json['body']),
      strength: serializer.fromJson<int>(json['strength']),
      evidenceCount: serializer.fromJson<int>(json['evidenceCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastSeenAt: serializer.fromJson<DateTime>(json['lastSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(
        $PersonaTraitsTable.$convertercategory.toJson(category),
      ),
      'body': serializer.toJson<String>(body),
      'strength': serializer.toJson<int>(strength),
      'evidenceCount': serializer.toJson<int>(evidenceCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastSeenAt': serializer.toJson<DateTime>(lastSeenAt),
    };
  }

  PersonaTraitRow copyWith({
    int? id,
    PersonaCategory? category,
    String? body,
    int? strength,
    int? evidenceCount,
    DateTime? createdAt,
    DateTime? lastSeenAt,
  }) => PersonaTraitRow(
    id: id ?? this.id,
    category: category ?? this.category,
    body: body ?? this.body,
    strength: strength ?? this.strength,
    evidenceCount: evidenceCount ?? this.evidenceCount,
    createdAt: createdAt ?? this.createdAt,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
  );
  PersonaTraitRow copyWithCompanion(PersonaTraitsCompanion data) {
    return PersonaTraitRow(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      body: data.body.present ? data.body.value : this.body,
      strength: data.strength.present ? data.strength.value : this.strength,
      evidenceCount: data.evidenceCount.present
          ? data.evidenceCount.value
          : this.evidenceCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonaTraitRow(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('body: $body, ')
          ..write('strength: $strength, ')
          ..write('evidenceCount: $evidenceCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    body,
    strength,
    evidenceCount,
    createdAt,
    lastSeenAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonaTraitRow &&
          other.id == this.id &&
          other.category == this.category &&
          other.body == this.body &&
          other.strength == this.strength &&
          other.evidenceCount == this.evidenceCount &&
          other.createdAt == this.createdAt &&
          other.lastSeenAt == this.lastSeenAt);
}

class PersonaTraitsCompanion extends UpdateCompanion<PersonaTraitRow> {
  final Value<int> id;
  final Value<PersonaCategory> category;
  final Value<String> body;
  final Value<int> strength;
  final Value<int> evidenceCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> lastSeenAt;
  const PersonaTraitsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.body = const Value.absent(),
    this.strength = const Value.absent(),
    this.evidenceCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
  });
  PersonaTraitsCompanion.insert({
    this.id = const Value.absent(),
    required PersonaCategory category,
    required String body,
    required int strength,
    this.evidenceCount = const Value.absent(),
    required DateTime createdAt,
    required DateTime lastSeenAt,
  }) : category = Value(category),
       body = Value(body),
       strength = Value(strength),
       createdAt = Value(createdAt),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<PersonaTraitRow> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? body,
    Expression<int>? strength,
    Expression<int>? evidenceCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastSeenAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (body != null) 'body': body,
      if (strength != null) 'strength': strength,
      if (evidenceCount != null) 'evidence_count': evidenceCount,
      if (createdAt != null) 'created_at': createdAt,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
    });
  }

  PersonaTraitsCompanion copyWith({
    Value<int>? id,
    Value<PersonaCategory>? category,
    Value<String>? body,
    Value<int>? strength,
    Value<int>? evidenceCount,
    Value<DateTime>? createdAt,
    Value<DateTime>? lastSeenAt,
  }) {
    return PersonaTraitsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      body: body ?? this.body,
      strength: strength ?? this.strength,
      evidenceCount: evidenceCount ?? this.evidenceCount,
      createdAt: createdAt ?? this.createdAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $PersonaTraitsTable.$convertercategory.toSql(category.value),
      );
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (strength.present) {
      map['strength'] = Variable<int>(strength.value);
    }
    if (evidenceCount.present) {
      map['evidence_count'] = Variable<int>(evidenceCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<DateTime>(lastSeenAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonaTraitsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('body: $body, ')
          ..write('strength: $strength, ')
          ..write('evidenceCount: $evidenceCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$ChatDatabase extends GeneratedDatabase {
  _$ChatDatabase(QueryExecutor e) : super(e);
  $ChatDatabaseManager get managers => $ChatDatabaseManager(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $ChatTurnsTable chatTurns = $ChatTurnsTable(this);
  late final $ChatUsageRowsTable chatUsageRows = $ChatUsageRowsTable(this);
  late final $WikiNotesTable wikiNotes = $WikiNotesTable(this);
  late final $PersonaTraitsTable personaTraits = $PersonaTraitsTable(this);
  late final Index chatUsageAt = Index(
    'chat_usage_at',
    'CREATE INDEX chat_usage_at ON chat_usage (at)',
  );
  late final Index wikiNotesUpdatedAt = Index(
    'wiki_notes_updated_at',
    'CREATE INDEX wiki_notes_updated_at ON wiki_notes (updated_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    conversations,
    chatTurns,
    chatUsageRows,
    wikiNotes,
    personaTraits,
    chatUsageAt,
    wikiNotesUpdatedAt,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conversations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chat_turns', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conversations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wiki_notes', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ConversationsTableCreateCompanionBuilder =
    ConversationsCompanion Function({
      required String id,
      required String title,
      Value<bool> titleEdited,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int?> memorizedSeq,
      Value<int?> personaSeq,
      Value<int> rowid,
    });
typedef $$ConversationsTableUpdateCompanionBuilder =
    ConversationsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<bool> titleEdited,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int?> memorizedSeq,
      Value<int?> personaSeq,
      Value<int> rowid,
    });

final class $$ConversationsTableReferences
    extends
        BaseReferences<_$ChatDatabase, $ConversationsTable, ConversationRow> {
  $$ConversationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ChatTurnsTable, List<ChatTurnRow>>
  _chatTurnsRefsTable(_$ChatDatabase db) => MultiTypedResultKey.fromTable(
    db.chatTurns,
    aliasName: 'conversations__id__chat_turns__conversation_id',
  );

  $$ChatTurnsTableProcessedTableManager get chatTurnsRefs {
    final manager = $$ChatTurnsTableTableManager(
      $_db,
      $_db.chatTurns,
    ).filter((f) => f.conversationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_chatTurnsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WikiNotesTable, List<WikiNoteRow>>
  _wikiNotesRefsTable(_$ChatDatabase db) => MultiTypedResultKey.fromTable(
    db.wikiNotes,
    aliasName: 'conversations__id__wiki_notes__source_conversation_id',
  );

  $$WikiNotesTableProcessedTableManager get wikiNotesRefs {
    final manager = $$WikiNotesTableTableManager($_db, $_db.wikiNotes).filter(
      (f) => f.sourceConversationId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_wikiNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConversationsTableFilterComposer
    extends Composer<_$ChatDatabase, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get titleEdited => $composableBuilder(
    column: $table.titleEdited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memorizedSeq => $composableBuilder(
    column: $table.memorizedSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personaSeq => $composableBuilder(
    column: $table.personaSeq,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> chatTurnsRefs(
    Expression<bool> Function($$ChatTurnsTableFilterComposer f) f,
  ) {
    final $$ChatTurnsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatTurns,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatTurnsTableFilterComposer(
            $db: $db,
            $table: $db.chatTurns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wikiNotesRefs(
    Expression<bool> Function($$WikiNotesTableFilterComposer f) f,
  ) {
    final $$WikiNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wikiNotes,
      getReferencedColumn: (t) => t.sourceConversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WikiNotesTableFilterComposer(
            $db: $db,
            $table: $db.wikiNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$ChatDatabase, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get titleEdited => $composableBuilder(
    column: $table.titleEdited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memorizedSeq => $composableBuilder(
    column: $table.memorizedSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personaSeq => $composableBuilder(
    column: $table.personaSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get titleEdited => $composableBuilder(
    column: $table.titleEdited,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get memorizedSeq => $composableBuilder(
    column: $table.memorizedSeq,
    builder: (column) => column,
  );

  GeneratedColumn<int> get personaSeq => $composableBuilder(
    column: $table.personaSeq,
    builder: (column) => column,
  );

  Expression<T> chatTurnsRefs<T extends Object>(
    Expression<T> Function($$ChatTurnsTableAnnotationComposer a) f,
  ) {
    final $$ChatTurnsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatTurns,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatTurnsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatTurns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wikiNotesRefs<T extends Object>(
    Expression<T> Function($$WikiNotesTableAnnotationComposer a) f,
  ) {
    final $$WikiNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wikiNotes,
      getReferencedColumn: (t) => t.sourceConversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WikiNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.wikiNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConversationsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $ConversationsTable,
          ConversationRow,
          $$ConversationsTableFilterComposer,
          $$ConversationsTableOrderingComposer,
          $$ConversationsTableAnnotationComposer,
          $$ConversationsTableCreateCompanionBuilder,
          $$ConversationsTableUpdateCompanionBuilder,
          (ConversationRow, $$ConversationsTableReferences),
          ConversationRow,
          PrefetchHooks Function({bool chatTurnsRefs, bool wikiNotesRefs})
        > {
  $$ConversationsTableTableManager(_$ChatDatabase db, $ConversationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> titleEdited = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> memorizedSeq = const Value.absent(),
                Value<int?> personaSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion(
                id: id,
                title: title,
                titleEdited: titleEdited,
                createdAt: createdAt,
                updatedAt: updatedAt,
                memorizedSeq: memorizedSeq,
                personaSeq: personaSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<bool> titleEdited = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int?> memorizedSeq = const Value.absent(),
                Value<int?> personaSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion.insert(
                id: id,
                title: title,
                titleEdited: titleEdited,
                createdAt: createdAt,
                updatedAt: updatedAt,
                memorizedSeq: memorizedSeq,
                personaSeq: personaSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ConversationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({chatTurnsRefs = false, wikiNotesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chatTurnsRefs) db.chatTurns,
                    if (wikiNotesRefs) db.wikiNotes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chatTurnsRefs)
                        await $_getPrefetchedData<
                          ConversationRow,
                          $ConversationsTable,
                          ChatTurnRow
                        >(
                          currentTable: table,
                          referencedTable: $$ConversationsTableReferences
                              ._chatTurnsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConversationsTableReferences(
                                db,
                                table,
                                p0,
                              ).chatTurnsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.conversationId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (wikiNotesRefs)
                        await $_getPrefetchedData<
                          ConversationRow,
                          $ConversationsTable,
                          WikiNoteRow
                        >(
                          currentTable: table,
                          referencedTable: $$ConversationsTableReferences
                              ._wikiNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConversationsTableReferences(
                                db,
                                table,
                                p0,
                              ).wikiNotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sourceConversationId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $ConversationsTable,
      ConversationRow,
      $$ConversationsTableFilterComposer,
      $$ConversationsTableOrderingComposer,
      $$ConversationsTableAnnotationComposer,
      $$ConversationsTableCreateCompanionBuilder,
      $$ConversationsTableUpdateCompanionBuilder,
      (ConversationRow, $$ConversationsTableReferences),
      ConversationRow,
      PrefetchHooks Function({bool chatTurnsRefs, bool wikiNotesRefs})
    >;
typedef $$ChatTurnsTableCreateCompanionBuilder =
    ChatTurnsCompanion Function({
      required String conversationId,
      required int seq,
      required String question,
      required String answer,
      required List<String> citedEntryIds,
      Value<bool> stopped,
      required ChatVendor vendor,
      required String model,
      required DateTime askedAt,
      Value<String> attachments,
      Value<AnswerRating?> rating,
      Value<String?> dislikeReasons,
      Value<String?> feedbackNote,
      Value<DateTime?> ratedAt,
      Value<AnswerRating?> learnedRating,
      Value<int> rowid,
    });
typedef $$ChatTurnsTableUpdateCompanionBuilder =
    ChatTurnsCompanion Function({
      Value<String> conversationId,
      Value<int> seq,
      Value<String> question,
      Value<String> answer,
      Value<List<String>> citedEntryIds,
      Value<bool> stopped,
      Value<ChatVendor> vendor,
      Value<String> model,
      Value<DateTime> askedAt,
      Value<String> attachments,
      Value<AnswerRating?> rating,
      Value<String?> dislikeReasons,
      Value<String?> feedbackNote,
      Value<DateTime?> ratedAt,
      Value<AnswerRating?> learnedRating,
      Value<int> rowid,
    });

final class $$ChatTurnsTableReferences
    extends BaseReferences<_$ChatDatabase, $ChatTurnsTable, ChatTurnRow> {
  $$ChatTurnsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConversationsTable _conversationIdTable(_$ChatDatabase db) => db
      .conversations
      .createAlias('chat_turns__conversation_id__conversations__id');

  $$ConversationsTableProcessedTableManager get conversationId {
    final $_column = $_itemColumn<String>('conversation_id')!;

    final manager = $$ConversationsTableTableManager(
      $_db,
      $_db.conversations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conversationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChatTurnsTableFilterComposer
    extends Composer<_$ChatDatabase, $ChatTurnsTable> {
  $$ChatTurnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get citedEntryIds => $composableBuilder(
    column: $table.citedEntryIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get stopped => $composableBuilder(
    column: $table.stopped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ChatVendor, ChatVendor, String> get vendor =>
      $composableBuilder(
        column: $table.vendor,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AnswerRating?, AnswerRating, String>
  get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get dislikeReasons => $composableBuilder(
    column: $table.dislikeReasons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feedbackNote => $composableBuilder(
    column: $table.feedbackNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ratedAt => $composableBuilder(
    column: $table.ratedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AnswerRating?, AnswerRating, String>
  get learnedRating => $composableBuilder(
    column: $table.learnedRating,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ConversationsTableFilterComposer get conversationId {
    final $$ConversationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableFilterComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatTurnsTableOrderingComposer
    extends Composer<_$ChatDatabase, $ChatTurnsTable> {
  $$ChatTurnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get citedEntryIds => $composableBuilder(
    column: $table.citedEntryIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stopped => $composableBuilder(
    column: $table.stopped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dislikeReasons => $composableBuilder(
    column: $table.dislikeReasons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feedbackNote => $composableBuilder(
    column: $table.feedbackNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ratedAt => $composableBuilder(
    column: $table.ratedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learnedRating => $composableBuilder(
    column: $table.learnedRating,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConversationsTableOrderingComposer get conversationId {
    final $$ConversationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableOrderingComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatTurnsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $ChatTurnsTable> {
  $$ChatTurnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get citedEntryIds =>
      $composableBuilder(
        column: $table.citedEntryIds,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get stopped =>
      $composableBuilder(column: $table.stopped, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ChatVendor, String> get vendor =>
      $composableBuilder(column: $table.vendor, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<DateTime> get askedAt =>
      $composableBuilder(column: $table.askedAt, builder: (column) => column);

  GeneratedColumn<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AnswerRating?, String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get dislikeReasons => $composableBuilder(
    column: $table.dislikeReasons,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feedbackNote => $composableBuilder(
    column: $table.feedbackNote,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ratedAt =>
      $composableBuilder(column: $table.ratedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AnswerRating?, String> get learnedRating =>
      $composableBuilder(
        column: $table.learnedRating,
        builder: (column) => column,
      );

  $$ConversationsTableAnnotationComposer get conversationId {
    final $$ConversationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableAnnotationComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatTurnsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $ChatTurnsTable,
          ChatTurnRow,
          $$ChatTurnsTableFilterComposer,
          $$ChatTurnsTableOrderingComposer,
          $$ChatTurnsTableAnnotationComposer,
          $$ChatTurnsTableCreateCompanionBuilder,
          $$ChatTurnsTableUpdateCompanionBuilder,
          (ChatTurnRow, $$ChatTurnsTableReferences),
          ChatTurnRow,
          PrefetchHooks Function({bool conversationId})
        > {
  $$ChatTurnsTableTableManager(_$ChatDatabase db, $ChatTurnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatTurnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatTurnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatTurnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> conversationId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<List<String>> citedEntryIds = const Value.absent(),
                Value<bool> stopped = const Value.absent(),
                Value<ChatVendor> vendor = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<DateTime> askedAt = const Value.absent(),
                Value<String> attachments = const Value.absent(),
                Value<AnswerRating?> rating = const Value.absent(),
                Value<String?> dislikeReasons = const Value.absent(),
                Value<String?> feedbackNote = const Value.absent(),
                Value<DateTime?> ratedAt = const Value.absent(),
                Value<AnswerRating?> learnedRating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatTurnsCompanion(
                conversationId: conversationId,
                seq: seq,
                question: question,
                answer: answer,
                citedEntryIds: citedEntryIds,
                stopped: stopped,
                vendor: vendor,
                model: model,
                askedAt: askedAt,
                attachments: attachments,
                rating: rating,
                dislikeReasons: dislikeReasons,
                feedbackNote: feedbackNote,
                ratedAt: ratedAt,
                learnedRating: learnedRating,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conversationId,
                required int seq,
                required String question,
                required String answer,
                required List<String> citedEntryIds,
                Value<bool> stopped = const Value.absent(),
                required ChatVendor vendor,
                required String model,
                required DateTime askedAt,
                Value<String> attachments = const Value.absent(),
                Value<AnswerRating?> rating = const Value.absent(),
                Value<String?> dislikeReasons = const Value.absent(),
                Value<String?> feedbackNote = const Value.absent(),
                Value<DateTime?> ratedAt = const Value.absent(),
                Value<AnswerRating?> learnedRating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatTurnsCompanion.insert(
                conversationId: conversationId,
                seq: seq,
                question: question,
                answer: answer,
                citedEntryIds: citedEntryIds,
                stopped: stopped,
                vendor: vendor,
                model: model,
                askedAt: askedAt,
                attachments: attachments,
                rating: rating,
                dislikeReasons: dislikeReasons,
                feedbackNote: feedbackNote,
                ratedAt: ratedAt,
                learnedRating: learnedRating,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChatTurnsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conversationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (conversationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.conversationId,
                                referencedTable: $$ChatTurnsTableReferences
                                    ._conversationIdTable(db),
                                referencedColumn: $$ChatTurnsTableReferences
                                    ._conversationIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChatTurnsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $ChatTurnsTable,
      ChatTurnRow,
      $$ChatTurnsTableFilterComposer,
      $$ChatTurnsTableOrderingComposer,
      $$ChatTurnsTableAnnotationComposer,
      $$ChatTurnsTableCreateCompanionBuilder,
      $$ChatTurnsTableUpdateCompanionBuilder,
      (ChatTurnRow, $$ChatTurnsTableReferences),
      ChatTurnRow,
      PrefetchHooks Function({bool conversationId})
    >;
typedef $$ChatUsageRowsTableCreateCompanionBuilder =
    ChatUsageRowsCompanion Function({
      Value<int> id,
      required DateTime at,
      required String questionKey,
      required ChatVendor vendor,
      required String model,
      Value<bool> fastMode,
      required ChatUsagePurpose purpose,
      required int round,
      required bool temporary,
      required int inputTokens,
      required int outputTokens,
      required int cacheReadTokens,
      required int cacheWriteTokens,
      Value<int?> reasoningTokens,
      Value<int> wikiIndexNotes,
      Value<int> wikiIndexChars,
      Value<int> readWikiCalls,
    });
typedef $$ChatUsageRowsTableUpdateCompanionBuilder =
    ChatUsageRowsCompanion Function({
      Value<int> id,
      Value<DateTime> at,
      Value<String> questionKey,
      Value<ChatVendor> vendor,
      Value<String> model,
      Value<bool> fastMode,
      Value<ChatUsagePurpose> purpose,
      Value<int> round,
      Value<bool> temporary,
      Value<int> inputTokens,
      Value<int> outputTokens,
      Value<int> cacheReadTokens,
      Value<int> cacheWriteTokens,
      Value<int?> reasoningTokens,
      Value<int> wikiIndexNotes,
      Value<int> wikiIndexChars,
      Value<int> readWikiCalls,
    });

class $$ChatUsageRowsTableFilterComposer
    extends Composer<_$ChatDatabase, $ChatUsageRowsTable> {
  $$ChatUsageRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionKey => $composableBuilder(
    column: $table.questionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ChatVendor, ChatVendor, String> get vendor =>
      $composableBuilder(
        column: $table.vendor,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fastMode => $composableBuilder(
    column: $table.fastMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ChatUsagePurpose, ChatUsagePurpose, String>
  get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get round => $composableBuilder(
    column: $table.round,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get temporary => $composableBuilder(
    column: $table.temporary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cacheReadTokens => $composableBuilder(
    column: $table.cacheReadTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cacheWriteTokens => $composableBuilder(
    column: $table.cacheWriteTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reasoningTokens => $composableBuilder(
    column: $table.reasoningTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wikiIndexNotes => $composableBuilder(
    column: $table.wikiIndexNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wikiIndexChars => $composableBuilder(
    column: $table.wikiIndexChars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readWikiCalls => $composableBuilder(
    column: $table.readWikiCalls,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatUsageRowsTableOrderingComposer
    extends Composer<_$ChatDatabase, $ChatUsageRowsTable> {
  $$ChatUsageRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionKey => $composableBuilder(
    column: $table.questionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vendor => $composableBuilder(
    column: $table.vendor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fastMode => $composableBuilder(
    column: $table.fastMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get round => $composableBuilder(
    column: $table.round,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get temporary => $composableBuilder(
    column: $table.temporary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cacheReadTokens => $composableBuilder(
    column: $table.cacheReadTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cacheWriteTokens => $composableBuilder(
    column: $table.cacheWriteTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reasoningTokens => $composableBuilder(
    column: $table.reasoningTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wikiIndexNotes => $composableBuilder(
    column: $table.wikiIndexNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wikiIndexChars => $composableBuilder(
    column: $table.wikiIndexChars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readWikiCalls => $composableBuilder(
    column: $table.readWikiCalls,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatUsageRowsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $ChatUsageRowsTable> {
  $$ChatUsageRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get questionKey => $composableBuilder(
    column: $table.questionKey,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ChatVendor, String> get vendor =>
      $composableBuilder(column: $table.vendor, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<bool> get fastMode =>
      $composableBuilder(column: $table.fastMode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ChatUsagePurpose, String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<int> get round =>
      $composableBuilder(column: $table.round, builder: (column) => column);

  GeneratedColumn<bool> get temporary =>
      $composableBuilder(column: $table.temporary, builder: (column) => column);

  GeneratedColumn<int> get inputTokens => $composableBuilder(
    column: $table.inputTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outputTokens => $composableBuilder(
    column: $table.outputTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cacheReadTokens => $composableBuilder(
    column: $table.cacheReadTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cacheWriteTokens => $composableBuilder(
    column: $table.cacheWriteTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reasoningTokens => $composableBuilder(
    column: $table.reasoningTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wikiIndexNotes => $composableBuilder(
    column: $table.wikiIndexNotes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wikiIndexChars => $composableBuilder(
    column: $table.wikiIndexChars,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readWikiCalls => $composableBuilder(
    column: $table.readWikiCalls,
    builder: (column) => column,
  );
}

class $$ChatUsageRowsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $ChatUsageRowsTable,
          ChatUsageRow,
          $$ChatUsageRowsTableFilterComposer,
          $$ChatUsageRowsTableOrderingComposer,
          $$ChatUsageRowsTableAnnotationComposer,
          $$ChatUsageRowsTableCreateCompanionBuilder,
          $$ChatUsageRowsTableUpdateCompanionBuilder,
          (
            ChatUsageRow,
            BaseReferences<_$ChatDatabase, $ChatUsageRowsTable, ChatUsageRow>,
          ),
          ChatUsageRow,
          PrefetchHooks Function()
        > {
  $$ChatUsageRowsTableTableManager(_$ChatDatabase db, $ChatUsageRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatUsageRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatUsageRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatUsageRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> questionKey = const Value.absent(),
                Value<ChatVendor> vendor = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<bool> fastMode = const Value.absent(),
                Value<ChatUsagePurpose> purpose = const Value.absent(),
                Value<int> round = const Value.absent(),
                Value<bool> temporary = const Value.absent(),
                Value<int> inputTokens = const Value.absent(),
                Value<int> outputTokens = const Value.absent(),
                Value<int> cacheReadTokens = const Value.absent(),
                Value<int> cacheWriteTokens = const Value.absent(),
                Value<int?> reasoningTokens = const Value.absent(),
                Value<int> wikiIndexNotes = const Value.absent(),
                Value<int> wikiIndexChars = const Value.absent(),
                Value<int> readWikiCalls = const Value.absent(),
              }) => ChatUsageRowsCompanion(
                id: id,
                at: at,
                questionKey: questionKey,
                vendor: vendor,
                model: model,
                fastMode: fastMode,
                purpose: purpose,
                round: round,
                temporary: temporary,
                inputTokens: inputTokens,
                outputTokens: outputTokens,
                cacheReadTokens: cacheReadTokens,
                cacheWriteTokens: cacheWriteTokens,
                reasoningTokens: reasoningTokens,
                wikiIndexNotes: wikiIndexNotes,
                wikiIndexChars: wikiIndexChars,
                readWikiCalls: readWikiCalls,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String questionKey,
                required ChatVendor vendor,
                required String model,
                Value<bool> fastMode = const Value.absent(),
                required ChatUsagePurpose purpose,
                required int round,
                required bool temporary,
                required int inputTokens,
                required int outputTokens,
                required int cacheReadTokens,
                required int cacheWriteTokens,
                Value<int?> reasoningTokens = const Value.absent(),
                Value<int> wikiIndexNotes = const Value.absent(),
                Value<int> wikiIndexChars = const Value.absent(),
                Value<int> readWikiCalls = const Value.absent(),
              }) => ChatUsageRowsCompanion.insert(
                id: id,
                at: at,
                questionKey: questionKey,
                vendor: vendor,
                model: model,
                fastMode: fastMode,
                purpose: purpose,
                round: round,
                temporary: temporary,
                inputTokens: inputTokens,
                outputTokens: outputTokens,
                cacheReadTokens: cacheReadTokens,
                cacheWriteTokens: cacheWriteTokens,
                reasoningTokens: reasoningTokens,
                wikiIndexNotes: wikiIndexNotes,
                wikiIndexChars: wikiIndexChars,
                readWikiCalls: readWikiCalls,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatUsageRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $ChatUsageRowsTable,
      ChatUsageRow,
      $$ChatUsageRowsTableFilterComposer,
      $$ChatUsageRowsTableOrderingComposer,
      $$ChatUsageRowsTableAnnotationComposer,
      $$ChatUsageRowsTableCreateCompanionBuilder,
      $$ChatUsageRowsTableUpdateCompanionBuilder,
      (
        ChatUsageRow,
        BaseReferences<_$ChatDatabase, $ChatUsageRowsTable, ChatUsageRow>,
      ),
      ChatUsageRow,
      PrefetchHooks Function()
    >;
typedef $$WikiNotesTableCreateCompanionBuilder =
    WikiNotesCompanion Function({
      Value<int> id,
      required String title,
      required String summary,
      required String body,
      Value<String?> sourceConversationId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<bool?> autoMemory,
      Value<WikiNoteKind?> kind,
    });
typedef $$WikiNotesTableUpdateCompanionBuilder =
    WikiNotesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> summary,
      Value<String> body,
      Value<String?> sourceConversationId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool?> autoMemory,
      Value<WikiNoteKind?> kind,
    });

final class $$WikiNotesTableReferences
    extends BaseReferences<_$ChatDatabase, $WikiNotesTable, WikiNoteRow> {
  $$WikiNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConversationsTable _sourceConversationIdTable(_$ChatDatabase db) => db
      .conversations
      .createAlias('wiki_notes__source_conversation_id__conversations__id');

  $$ConversationsTableProcessedTableManager? get sourceConversationId {
    final $_column = $_itemColumn<String>('source_conversation_id');
    if ($_column == null) return null;
    final manager = $$ConversationsTableTableManager(
      $_db,
      $_db.conversations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _sourceConversationIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WikiNotesTableFilterComposer
    extends Composer<_$ChatDatabase, $WikiNotesTable> {
  $$WikiNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoMemory => $composableBuilder(
    column: $table.autoMemory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WikiNoteKind?, WikiNoteKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ConversationsTableFilterComposer get sourceConversationId {
    final $$ConversationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceConversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableFilterComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WikiNotesTableOrderingComposer
    extends Composer<_$ChatDatabase, $WikiNotesTable> {
  $$WikiNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoMemory => $composableBuilder(
    column: $table.autoMemory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConversationsTableOrderingComposer get sourceConversationId {
    final $$ConversationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceConversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableOrderingComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WikiNotesTableAnnotationComposer
    extends Composer<_$ChatDatabase, $WikiNotesTable> {
  $$WikiNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get autoMemory => $composableBuilder(
    column: $table.autoMemory,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<WikiNoteKind?, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  $$ConversationsTableAnnotationComposer get sourceConversationId {
    final $$ConversationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceConversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableAnnotationComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WikiNotesTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $WikiNotesTable,
          WikiNoteRow,
          $$WikiNotesTableFilterComposer,
          $$WikiNotesTableOrderingComposer,
          $$WikiNotesTableAnnotationComposer,
          $$WikiNotesTableCreateCompanionBuilder,
          $$WikiNotesTableUpdateCompanionBuilder,
          (WikiNoteRow, $$WikiNotesTableReferences),
          WikiNoteRow,
          PrefetchHooks Function({bool sourceConversationId})
        > {
  $$WikiNotesTableTableManager(_$ChatDatabase db, $WikiNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WikiNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WikiNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WikiNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> sourceConversationId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool?> autoMemory = const Value.absent(),
                Value<WikiNoteKind?> kind = const Value.absent(),
              }) => WikiNotesCompanion(
                id: id,
                title: title,
                summary: summary,
                body: body,
                sourceConversationId: sourceConversationId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                autoMemory: autoMemory,
                kind: kind,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String summary,
                required String body,
                Value<String?> sourceConversationId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool?> autoMemory = const Value.absent(),
                Value<WikiNoteKind?> kind = const Value.absent(),
              }) => WikiNotesCompanion.insert(
                id: id,
                title: title,
                summary: summary,
                body: body,
                sourceConversationId: sourceConversationId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                autoMemory: autoMemory,
                kind: kind,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WikiNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceConversationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sourceConversationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sourceConversationId,
                                referencedTable: $$WikiNotesTableReferences
                                    ._sourceConversationIdTable(db),
                                referencedColumn: $$WikiNotesTableReferences
                                    ._sourceConversationIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WikiNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $WikiNotesTable,
      WikiNoteRow,
      $$WikiNotesTableFilterComposer,
      $$WikiNotesTableOrderingComposer,
      $$WikiNotesTableAnnotationComposer,
      $$WikiNotesTableCreateCompanionBuilder,
      $$WikiNotesTableUpdateCompanionBuilder,
      (WikiNoteRow, $$WikiNotesTableReferences),
      WikiNoteRow,
      PrefetchHooks Function({bool sourceConversationId})
    >;
typedef $$PersonaTraitsTableCreateCompanionBuilder =
    PersonaTraitsCompanion Function({
      Value<int> id,
      required PersonaCategory category,
      required String body,
      required int strength,
      Value<int> evidenceCount,
      required DateTime createdAt,
      required DateTime lastSeenAt,
    });
typedef $$PersonaTraitsTableUpdateCompanionBuilder =
    PersonaTraitsCompanion Function({
      Value<int> id,
      Value<PersonaCategory> category,
      Value<String> body,
      Value<int> strength,
      Value<int> evidenceCount,
      Value<DateTime> createdAt,
      Value<DateTime> lastSeenAt,
    });

class $$PersonaTraitsTableFilterComposer
    extends Composer<_$ChatDatabase, $PersonaTraitsTable> {
  $$PersonaTraitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PersonaCategory, PersonaCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get evidenceCount => $composableBuilder(
    column: $table.evidenceCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonaTraitsTableOrderingComposer
    extends Composer<_$ChatDatabase, $PersonaTraitsTable> {
  $$PersonaTraitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get evidenceCount => $composableBuilder(
    column: $table.evidenceCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonaTraitsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $PersonaTraitsTable> {
  $$PersonaTraitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PersonaCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get strength =>
      $composableBuilder(column: $table.strength, builder: (column) => column);

  GeneratedColumn<int> get evidenceCount => $composableBuilder(
    column: $table.evidenceCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );
}

class $$PersonaTraitsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $PersonaTraitsTable,
          PersonaTraitRow,
          $$PersonaTraitsTableFilterComposer,
          $$PersonaTraitsTableOrderingComposer,
          $$PersonaTraitsTableAnnotationComposer,
          $$PersonaTraitsTableCreateCompanionBuilder,
          $$PersonaTraitsTableUpdateCompanionBuilder,
          (
            PersonaTraitRow,
            BaseReferences<
              _$ChatDatabase,
              $PersonaTraitsTable,
              PersonaTraitRow
            >,
          ),
          PersonaTraitRow,
          PrefetchHooks Function()
        > {
  $$PersonaTraitsTableTableManager(_$ChatDatabase db, $PersonaTraitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonaTraitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonaTraitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonaTraitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<PersonaCategory> category = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> strength = const Value.absent(),
                Value<int> evidenceCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> lastSeenAt = const Value.absent(),
              }) => PersonaTraitsCompanion(
                id: id,
                category: category,
                body: body,
                strength: strength,
                evidenceCount: evidenceCount,
                createdAt: createdAt,
                lastSeenAt: lastSeenAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required PersonaCategory category,
                required String body,
                required int strength,
                Value<int> evidenceCount = const Value.absent(),
                required DateTime createdAt,
                required DateTime lastSeenAt,
              }) => PersonaTraitsCompanion.insert(
                id: id,
                category: category,
                body: body,
                strength: strength,
                evidenceCount: evidenceCount,
                createdAt: createdAt,
                lastSeenAt: lastSeenAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonaTraitsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $PersonaTraitsTable,
      PersonaTraitRow,
      $$PersonaTraitsTableFilterComposer,
      $$PersonaTraitsTableOrderingComposer,
      $$PersonaTraitsTableAnnotationComposer,
      $$PersonaTraitsTableCreateCompanionBuilder,
      $$PersonaTraitsTableUpdateCompanionBuilder,
      (
        PersonaTraitRow,
        BaseReferences<_$ChatDatabase, $PersonaTraitsTable, PersonaTraitRow>,
      ),
      PersonaTraitRow,
      PrefetchHooks Function()
    >;

class $ChatDatabaseManager {
  final _$ChatDatabase _db;
  $ChatDatabaseManager(this._db);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$ChatTurnsTableTableManager get chatTurns =>
      $$ChatTurnsTableTableManager(_db, _db.chatTurns);
  $$ChatUsageRowsTableTableManager get chatUsageRows =>
      $$ChatUsageRowsTableTableManager(_db, _db.chatUsageRows);
  $$WikiNotesTableTableManager get wikiNotes =>
      $$WikiNotesTableTableManager(_db, _db.wikiNotes);
  $$PersonaTraitsTableTableManager get personaTraits =>
      $$PersonaTraitsTableTableManager(_db, _db.personaTraits);
}
