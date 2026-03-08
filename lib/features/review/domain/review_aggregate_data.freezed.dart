// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_aggregate_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewAggregateData {

/// Number of tasks in the inbox.
 int get inboxCount;/// Number of overdue tasks (dueDate < now, not completed).
 int get overdueCount;/// Number of projects with healthStatus 'stalled' or 'needs_action'.
 int get staleProjectCount;/// Number of waiting-for tasks.
 int get waitingForCount;/// Days since the oldest waiting-for task was delegated.
 int get oldestWaitingForDays;
/// Create a copy of ReviewAggregateData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewAggregateDataCopyWith<ReviewAggregateData> get copyWith => _$ReviewAggregateDataCopyWithImpl<ReviewAggregateData>(this as ReviewAggregateData, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewAggregateData&&(identical(other.inboxCount, inboxCount) || other.inboxCount == inboxCount)&&(identical(other.overdueCount, overdueCount) || other.overdueCount == overdueCount)&&(identical(other.staleProjectCount, staleProjectCount) || other.staleProjectCount == staleProjectCount)&&(identical(other.waitingForCount, waitingForCount) || other.waitingForCount == waitingForCount)&&(identical(other.oldestWaitingForDays, oldestWaitingForDays) || other.oldestWaitingForDays == oldestWaitingForDays));
}


@override
int get hashCode => Object.hash(runtimeType,inboxCount,overdueCount,staleProjectCount,waitingForCount,oldestWaitingForDays);

@override
String toString() {
  return 'ReviewAggregateData(inboxCount: $inboxCount, overdueCount: $overdueCount, staleProjectCount: $staleProjectCount, waitingForCount: $waitingForCount, oldestWaitingForDays: $oldestWaitingForDays)';
}


}

/// @nodoc
abstract mixin class $ReviewAggregateDataCopyWith<$Res>  {
  factory $ReviewAggregateDataCopyWith(ReviewAggregateData value, $Res Function(ReviewAggregateData) _then) = _$ReviewAggregateDataCopyWithImpl;
@useResult
$Res call({
 int inboxCount, int overdueCount, int staleProjectCount, int waitingForCount, int oldestWaitingForDays
});




}
/// @nodoc
class _$ReviewAggregateDataCopyWithImpl<$Res>
    implements $ReviewAggregateDataCopyWith<$Res> {
  _$ReviewAggregateDataCopyWithImpl(this._self, this._then);

  final ReviewAggregateData _self;
  final $Res Function(ReviewAggregateData) _then;

/// Create a copy of ReviewAggregateData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inboxCount = null,Object? overdueCount = null,Object? staleProjectCount = null,Object? waitingForCount = null,Object? oldestWaitingForDays = null,}) {
  return _then(_self.copyWith(
inboxCount: null == inboxCount ? _self.inboxCount : inboxCount // ignore: cast_nullable_to_non_nullable
as int,overdueCount: null == overdueCount ? _self.overdueCount : overdueCount // ignore: cast_nullable_to_non_nullable
as int,staleProjectCount: null == staleProjectCount ? _self.staleProjectCount : staleProjectCount // ignore: cast_nullable_to_non_nullable
as int,waitingForCount: null == waitingForCount ? _self.waitingForCount : waitingForCount // ignore: cast_nullable_to_non_nullable
as int,oldestWaitingForDays: null == oldestWaitingForDays ? _self.oldestWaitingForDays : oldestWaitingForDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewAggregateData].
extension ReviewAggregateDataPatterns on ReviewAggregateData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewAggregateData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewAggregateData() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewAggregateData value)  $default,){
final _that = this;
switch (_that) {
case _ReviewAggregateData():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewAggregateData value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewAggregateData() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int inboxCount,  int overdueCount,  int staleProjectCount,  int waitingForCount,  int oldestWaitingForDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewAggregateData() when $default != null:
return $default(_that.inboxCount,_that.overdueCount,_that.staleProjectCount,_that.waitingForCount,_that.oldestWaitingForDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int inboxCount,  int overdueCount,  int staleProjectCount,  int waitingForCount,  int oldestWaitingForDays)  $default,) {final _that = this;
switch (_that) {
case _ReviewAggregateData():
return $default(_that.inboxCount,_that.overdueCount,_that.staleProjectCount,_that.waitingForCount,_that.oldestWaitingForDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int inboxCount,  int overdueCount,  int staleProjectCount,  int waitingForCount,  int oldestWaitingForDays)?  $default,) {final _that = this;
switch (_that) {
case _ReviewAggregateData() when $default != null:
return $default(_that.inboxCount,_that.overdueCount,_that.staleProjectCount,_that.waitingForCount,_that.oldestWaitingForDays);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewAggregateData implements ReviewAggregateData {
  const _ReviewAggregateData({this.inboxCount = 0, this.overdueCount = 0, this.staleProjectCount = 0, this.waitingForCount = 0, this.oldestWaitingForDays = 0});
  

/// Number of tasks in the inbox.
@override@JsonKey() final  int inboxCount;
/// Number of overdue tasks (dueDate < now, not completed).
@override@JsonKey() final  int overdueCount;
/// Number of projects with healthStatus 'stalled' or 'needs_action'.
@override@JsonKey() final  int staleProjectCount;
/// Number of waiting-for tasks.
@override@JsonKey() final  int waitingForCount;
/// Days since the oldest waiting-for task was delegated.
@override@JsonKey() final  int oldestWaitingForDays;

/// Create a copy of ReviewAggregateData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewAggregateDataCopyWith<_ReviewAggregateData> get copyWith => __$ReviewAggregateDataCopyWithImpl<_ReviewAggregateData>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewAggregateData&&(identical(other.inboxCount, inboxCount) || other.inboxCount == inboxCount)&&(identical(other.overdueCount, overdueCount) || other.overdueCount == overdueCount)&&(identical(other.staleProjectCount, staleProjectCount) || other.staleProjectCount == staleProjectCount)&&(identical(other.waitingForCount, waitingForCount) || other.waitingForCount == waitingForCount)&&(identical(other.oldestWaitingForDays, oldestWaitingForDays) || other.oldestWaitingForDays == oldestWaitingForDays));
}


@override
int get hashCode => Object.hash(runtimeType,inboxCount,overdueCount,staleProjectCount,waitingForCount,oldestWaitingForDays);

@override
String toString() {
  return 'ReviewAggregateData(inboxCount: $inboxCount, overdueCount: $overdueCount, staleProjectCount: $staleProjectCount, waitingForCount: $waitingForCount, oldestWaitingForDays: $oldestWaitingForDays)';
}


}

/// @nodoc
abstract mixin class _$ReviewAggregateDataCopyWith<$Res> implements $ReviewAggregateDataCopyWith<$Res> {
  factory _$ReviewAggregateDataCopyWith(_ReviewAggregateData value, $Res Function(_ReviewAggregateData) _then) = __$ReviewAggregateDataCopyWithImpl;
@override @useResult
$Res call({
 int inboxCount, int overdueCount, int staleProjectCount, int waitingForCount, int oldestWaitingForDays
});




}
/// @nodoc
class __$ReviewAggregateDataCopyWithImpl<$Res>
    implements _$ReviewAggregateDataCopyWith<$Res> {
  __$ReviewAggregateDataCopyWithImpl(this._self, this._then);

  final _ReviewAggregateData _self;
  final $Res Function(_ReviewAggregateData) _then;

/// Create a copy of ReviewAggregateData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inboxCount = null,Object? overdueCount = null,Object? staleProjectCount = null,Object? waitingForCount = null,Object? oldestWaitingForDays = null,}) {
  return _then(_ReviewAggregateData(
inboxCount: null == inboxCount ? _self.inboxCount : inboxCount // ignore: cast_nullable_to_non_nullable
as int,overdueCount: null == overdueCount ? _self.overdueCount : overdueCount // ignore: cast_nullable_to_non_nullable
as int,staleProjectCount: null == staleProjectCount ? _self.staleProjectCount : staleProjectCount // ignore: cast_nullable_to_non_nullable
as int,waitingForCount: null == waitingForCount ? _self.waitingForCount : waitingForCount // ignore: cast_nullable_to_non_nullable
as int,oldestWaitingForDays: null == oldestWaitingForDays ? _self.oldestWaitingForDays : oldestWaitingForDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
