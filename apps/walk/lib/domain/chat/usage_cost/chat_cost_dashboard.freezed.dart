// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_cost_dashboard.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UsageCost {

 double get knownUsd; int get pricedRequests; int get unpricedRequests;
/// Create a copy of UsageCost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UsageCostCopyWith<UsageCost> get copyWith => _$UsageCostCopyWithImpl<UsageCost>(this as UsageCost, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UsageCost&&(identical(other.knownUsd, knownUsd) || other.knownUsd == knownUsd)&&(identical(other.pricedRequests, pricedRequests) || other.pricedRequests == pricedRequests)&&(identical(other.unpricedRequests, unpricedRequests) || other.unpricedRequests == unpricedRequests));
}


@override
int get hashCode => Object.hash(runtimeType,knownUsd,pricedRequests,unpricedRequests);

@override
String toString() {
  return 'UsageCost(knownUsd: $knownUsd, pricedRequests: $pricedRequests, unpricedRequests: $unpricedRequests)';
}


}

/// @nodoc
abstract mixin class $UsageCostCopyWith<$Res>  {
  factory $UsageCostCopyWith(UsageCost value, $Res Function(UsageCost) _then) = _$UsageCostCopyWithImpl;
@useResult
$Res call({
 double knownUsd, int pricedRequests, int unpricedRequests
});




}
/// @nodoc
class _$UsageCostCopyWithImpl<$Res>
    implements $UsageCostCopyWith<$Res> {
  _$UsageCostCopyWithImpl(this._self, this._then);

  final UsageCost _self;
  final $Res Function(UsageCost) _then;

/// Create a copy of UsageCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? knownUsd = null,Object? pricedRequests = null,Object? unpricedRequests = null,}) {
  return _then(UsageCost(
knownUsd: null == knownUsd ? _self.knownUsd : knownUsd // ignore: cast_nullable_to_non_nullable
as double,pricedRequests: null == pricedRequests ? _self.pricedRequests : pricedRequests // ignore: cast_nullable_to_non_nullable
as int,unpricedRequests: null == unpricedRequests ? _self.unpricedRequests : unpricedRequests // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UsageCost].
extension UsageCostPatterns on UsageCost {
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
mixin _$ChatCostLine {

 ChatVendor? get vendor; ChatUsageFeature? get feature; String? get model; UsageCost get cost; int get requests; int get inputTokens; int get outputTokens;
/// Create a copy of ChatCostLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatCostLineCopyWith<ChatCostLine> get copyWith => _$ChatCostLineCopyWithImpl<ChatCostLine>(this as ChatCostLine, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatCostLine&&(identical(other.vendor, vendor) || other.vendor == vendor)&&(identical(other.feature, feature) || other.feature == feature)&&(identical(other.model, model) || other.model == model)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.requests, requests) || other.requests == requests)&&(identical(other.inputTokens, inputTokens) || other.inputTokens == inputTokens)&&(identical(other.outputTokens, outputTokens) || other.outputTokens == outputTokens));
}


@override
int get hashCode => Object.hash(runtimeType,vendor,feature,model,cost,requests,inputTokens,outputTokens);

@override
String toString() {
  return 'ChatCostLine(vendor: $vendor, feature: $feature, model: $model, cost: $cost, requests: $requests, inputTokens: $inputTokens, outputTokens: $outputTokens)';
}


}

/// @nodoc
abstract mixin class $ChatCostLineCopyWith<$Res>  {
  factory $ChatCostLineCopyWith(ChatCostLine value, $Res Function(ChatCostLine) _then) = _$ChatCostLineCopyWithImpl;
@useResult
$Res call({
 ChatVendor? vendor, ChatUsageFeature? feature, String? model, UsageCost cost, int requests, int inputTokens, int outputTokens
});




}
/// @nodoc
class _$ChatCostLineCopyWithImpl<$Res>
    implements $ChatCostLineCopyWith<$Res> {
  _$ChatCostLineCopyWithImpl(this._self, this._then);

  final ChatCostLine _self;
  final $Res Function(ChatCostLine) _then;

/// Create a copy of ChatCostLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vendor = freezed,Object? feature = freezed,Object? model = freezed,Object? cost = null,Object? requests = null,Object? inputTokens = null,Object? outputTokens = null,}) {
  return _then(ChatCostLine(
vendor: freezed == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ChatVendor?,feature: freezed == feature ? _self.feature : feature // ignore: cast_nullable_to_non_nullable
as ChatUsageFeature?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as UsageCost,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as int,inputTokens: null == inputTokens ? _self.inputTokens : inputTokens // ignore: cast_nullable_to_non_nullable
as int,outputTokens: null == outputTokens ? _self.outputTokens : outputTokens // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatCostLine].
extension ChatCostLinePatterns on ChatCostLine {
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
mixin _$ChatCostBucket {

 DateTime get start; DateTime get end; UsageCost get total; List<ChatCostLine> get vendors; List<ChatCostLine> get features; List<ChatCostLine> get models;
/// Create a copy of ChatCostBucket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatCostBucketCopyWith<ChatCostBucket> get copyWith => _$ChatCostBucketCopyWithImpl<ChatCostBucket>(this as ChatCostBucket, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatCostBucket&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.vendors, vendors)&&const DeepCollectionEquality().equals(other.features, features)&&const DeepCollectionEquality().equals(other.models, models));
}


@override
int get hashCode => Object.hash(runtimeType,start,end,total,const DeepCollectionEquality().hash(vendors),const DeepCollectionEquality().hash(features),const DeepCollectionEquality().hash(models));

@override
String toString() {
  return 'ChatCostBucket(start: $start, end: $end, total: $total, vendors: $vendors, features: $features, models: $models)';
}


}

/// @nodoc
abstract mixin class $ChatCostBucketCopyWith<$Res>  {
  factory $ChatCostBucketCopyWith(ChatCostBucket value, $Res Function(ChatCostBucket) _then) = _$ChatCostBucketCopyWithImpl;
@useResult
$Res call({
 DateTime start, DateTime end, UsageCost total, List<ChatCostLine> vendors, List<ChatCostLine> features, List<ChatCostLine> models
});




}
/// @nodoc
class _$ChatCostBucketCopyWithImpl<$Res>
    implements $ChatCostBucketCopyWith<$Res> {
  _$ChatCostBucketCopyWithImpl(this._self, this._then);

  final ChatCostBucket _self;
  final $Res Function(ChatCostBucket) _then;

/// Create a copy of ChatCostBucket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? total = null,Object? vendors = null,Object? features = null,Object? models = null,}) {
  return _then(ChatCostBucket(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as UsageCost,vendors: null == vendors ? _self.vendors : vendors // ignore: cast_nullable_to_non_nullable
as List<ChatCostLine>,features: null == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as List<ChatCostLine>,models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as List<ChatCostLine>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatCostBucket].
extension ChatCostBucketPatterns on ChatCostBucket {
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
