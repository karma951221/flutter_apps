// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_usage_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatUsageDailyRow {

 DateTime get date; ChatVendor get vendor; String get model; ChatUsagePurpose get purpose; bool get fastMode; int get requests; int get inputTokens; int get outputTokens; int get cacheReadTokens; int get cacheWriteTokens;
/// Create a copy of ChatUsageDailyRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatUsageDailyRowCopyWith<ChatUsageDailyRow> get copyWith => _$ChatUsageDailyRowCopyWithImpl<ChatUsageDailyRow>(this as ChatUsageDailyRow, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatUsageDailyRow&&(identical(other.date, date) || other.date == date)&&(identical(other.vendor, vendor) || other.vendor == vendor)&&(identical(other.model, model) || other.model == model)&&(identical(other.purpose, purpose) || other.purpose == purpose)&&(identical(other.fastMode, fastMode) || other.fastMode == fastMode)&&(identical(other.requests, requests) || other.requests == requests)&&(identical(other.inputTokens, inputTokens) || other.inputTokens == inputTokens)&&(identical(other.outputTokens, outputTokens) || other.outputTokens == outputTokens)&&(identical(other.cacheReadTokens, cacheReadTokens) || other.cacheReadTokens == cacheReadTokens)&&(identical(other.cacheWriteTokens, cacheWriteTokens) || other.cacheWriteTokens == cacheWriteTokens));
}


@override
int get hashCode => Object.hash(runtimeType,date,vendor,model,purpose,fastMode,requests,inputTokens,outputTokens,cacheReadTokens,cacheWriteTokens);

@override
String toString() {
  return 'ChatUsageDailyRow(date: $date, vendor: $vendor, model: $model, purpose: $purpose, fastMode: $fastMode, requests: $requests, inputTokens: $inputTokens, outputTokens: $outputTokens, cacheReadTokens: $cacheReadTokens, cacheWriteTokens: $cacheWriteTokens)';
}


}

/// @nodoc
abstract mixin class $ChatUsageDailyRowCopyWith<$Res>  {
  factory $ChatUsageDailyRowCopyWith(ChatUsageDailyRow value, $Res Function(ChatUsageDailyRow) _then) = _$ChatUsageDailyRowCopyWithImpl;
@useResult
$Res call({
 DateTime date, ChatVendor vendor, String model, ChatUsagePurpose purpose, bool fastMode, int requests, int inputTokens, int outputTokens, int cacheReadTokens, int cacheWriteTokens
});




}
/// @nodoc
class _$ChatUsageDailyRowCopyWithImpl<$Res>
    implements $ChatUsageDailyRowCopyWith<$Res> {
  _$ChatUsageDailyRowCopyWithImpl(this._self, this._then);

  final ChatUsageDailyRow _self;
  final $Res Function(ChatUsageDailyRow) _then;

/// Create a copy of ChatUsageDailyRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? vendor = null,Object? model = null,Object? purpose = null,Object? fastMode = null,Object? requests = null,Object? inputTokens = null,Object? outputTokens = null,Object? cacheReadTokens = null,Object? cacheWriteTokens = null,}) {
  return _then(ChatUsageDailyRow(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,vendor: null == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as ChatUsagePurpose,fastMode: null == fastMode ? _self.fastMode : fastMode // ignore: cast_nullable_to_non_nullable
as bool,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as int,inputTokens: null == inputTokens ? _self.inputTokens : inputTokens // ignore: cast_nullable_to_non_nullable
as int,outputTokens: null == outputTokens ? _self.outputTokens : outputTokens // ignore: cast_nullable_to_non_nullable
as int,cacheReadTokens: null == cacheReadTokens ? _self.cacheReadTokens : cacheReadTokens // ignore: cast_nullable_to_non_nullable
as int,cacheWriteTokens: null == cacheWriteTokens ? _self.cacheWriteTokens : cacheWriteTokens // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatUsageDailyRow].
extension ChatUsageDailyRowPatterns on ChatUsageDailyRow {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

/// @nodoc
mixin _$ChatUsageWikiStats {

 int get questions; double get avgIndexNotes; double get avgIndexChars; int get questionsWithReadWiki;
/// Create a copy of ChatUsageWikiStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatUsageWikiStatsCopyWith<ChatUsageWikiStats> get copyWith => _$ChatUsageWikiStatsCopyWithImpl<ChatUsageWikiStats>(this as ChatUsageWikiStats, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatUsageWikiStats&&(identical(other.questions, questions) || other.questions == questions)&&(identical(other.avgIndexNotes, avgIndexNotes) || other.avgIndexNotes == avgIndexNotes)&&(identical(other.avgIndexChars, avgIndexChars) || other.avgIndexChars == avgIndexChars)&&(identical(other.questionsWithReadWiki, questionsWithReadWiki) || other.questionsWithReadWiki == questionsWithReadWiki));
}


@override
int get hashCode => Object.hash(runtimeType,questions,avgIndexNotes,avgIndexChars,questionsWithReadWiki);

@override
String toString() {
  return 'ChatUsageWikiStats(questions: $questions, avgIndexNotes: $avgIndexNotes, avgIndexChars: $avgIndexChars, questionsWithReadWiki: $questionsWithReadWiki)';
}


}

/// @nodoc
abstract mixin class $ChatUsageWikiStatsCopyWith<$Res>  {
  factory $ChatUsageWikiStatsCopyWith(ChatUsageWikiStats value, $Res Function(ChatUsageWikiStats) _then) = _$ChatUsageWikiStatsCopyWithImpl;
@useResult
$Res call({
 int questions, double avgIndexNotes, double avgIndexChars, int questionsWithReadWiki
});




}
/// @nodoc
class _$ChatUsageWikiStatsCopyWithImpl<$Res>
    implements $ChatUsageWikiStatsCopyWith<$Res> {
  _$ChatUsageWikiStatsCopyWithImpl(this._self, this._then);

  final ChatUsageWikiStats _self;
  final $Res Function(ChatUsageWikiStats) _then;

/// Create a copy of ChatUsageWikiStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? questions = null,Object? avgIndexNotes = null,Object? avgIndexChars = null,Object? questionsWithReadWiki = null,}) {
  return _then(ChatUsageWikiStats(
questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as int,avgIndexNotes: null == avgIndexNotes ? _self.avgIndexNotes : avgIndexNotes // ignore: cast_nullable_to_non_nullable
as double,avgIndexChars: null == avgIndexChars ? _self.avgIndexChars : avgIndexChars // ignore: cast_nullable_to_non_nullable
as double,questionsWithReadWiki: null == questionsWithReadWiki ? _self.questionsWithReadWiki : questionsWithReadWiki // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatUsageWikiStats].
extension ChatUsageWikiStatsPatterns on ChatUsageWikiStats {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

// dart format on
