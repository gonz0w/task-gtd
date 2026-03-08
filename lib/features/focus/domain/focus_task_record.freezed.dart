// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'focus_task_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FocusTaskRecord {

 String get taskId; String get taskTitle; DateTime get startedAt; DateTime? get endedAt; bool get wasCompleted; int get subtasksCheckedDuringFocus; int? get estimatedMinutes;
/// Create a copy of FocusTaskRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FocusTaskRecordCopyWith<FocusTaskRecord> get copyWith => _$FocusTaskRecordCopyWithImpl<FocusTaskRecord>(this as FocusTaskRecord, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FocusTaskRecord&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskTitle, taskTitle) || other.taskTitle == taskTitle)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.wasCompleted, wasCompleted) || other.wasCompleted == wasCompleted)&&(identical(other.subtasksCheckedDuringFocus, subtasksCheckedDuringFocus) || other.subtasksCheckedDuringFocus == subtasksCheckedDuringFocus)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes));
}


@override
int get hashCode => Object.hash(runtimeType,taskId,taskTitle,startedAt,endedAt,wasCompleted,subtasksCheckedDuringFocus,estimatedMinutes);

@override
String toString() {
  return 'FocusTaskRecord(taskId: $taskId, taskTitle: $taskTitle, startedAt: $startedAt, endedAt: $endedAt, wasCompleted: $wasCompleted, subtasksCheckedDuringFocus: $subtasksCheckedDuringFocus, estimatedMinutes: $estimatedMinutes)';
}


}

/// @nodoc
abstract mixin class $FocusTaskRecordCopyWith<$Res>  {
  factory $FocusTaskRecordCopyWith(FocusTaskRecord value, $Res Function(FocusTaskRecord) _then) = _$FocusTaskRecordCopyWithImpl;
@useResult
$Res call({
 String taskId, String taskTitle, DateTime startedAt, DateTime? endedAt, bool wasCompleted, int subtasksCheckedDuringFocus, int? estimatedMinutes
});




}
/// @nodoc
class _$FocusTaskRecordCopyWithImpl<$Res>
    implements $FocusTaskRecordCopyWith<$Res> {
  _$FocusTaskRecordCopyWithImpl(this._self, this._then);

  final FocusTaskRecord _self;
  final $Res Function(FocusTaskRecord) _then;

/// Create a copy of FocusTaskRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? taskTitle = null,Object? startedAt = null,Object? endedAt = freezed,Object? wasCompleted = null,Object? subtasksCheckedDuringFocus = null,Object? estimatedMinutes = freezed,}) {
  return _then(_self.copyWith(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskTitle: null == taskTitle ? _self.taskTitle : taskTitle // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,wasCompleted: null == wasCompleted ? _self.wasCompleted : wasCompleted // ignore: cast_nullable_to_non_nullable
as bool,subtasksCheckedDuringFocus: null == subtasksCheckedDuringFocus ? _self.subtasksCheckedDuringFocus : subtasksCheckedDuringFocus // ignore: cast_nullable_to_non_nullable
as int,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [FocusTaskRecord].
extension FocusTaskRecordPatterns on FocusTaskRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FocusTaskRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FocusTaskRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FocusTaskRecord value)  $default,){
final _that = this;
switch (_that) {
case _FocusTaskRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FocusTaskRecord value)?  $default,){
final _that = this;
switch (_that) {
case _FocusTaskRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String taskId,  String taskTitle,  DateTime startedAt,  DateTime? endedAt,  bool wasCompleted,  int subtasksCheckedDuringFocus,  int? estimatedMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FocusTaskRecord() when $default != null:
return $default(_that.taskId,_that.taskTitle,_that.startedAt,_that.endedAt,_that.wasCompleted,_that.subtasksCheckedDuringFocus,_that.estimatedMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String taskId,  String taskTitle,  DateTime startedAt,  DateTime? endedAt,  bool wasCompleted,  int subtasksCheckedDuringFocus,  int? estimatedMinutes)  $default,) {final _that = this;
switch (_that) {
case _FocusTaskRecord():
return $default(_that.taskId,_that.taskTitle,_that.startedAt,_that.endedAt,_that.wasCompleted,_that.subtasksCheckedDuringFocus,_that.estimatedMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String taskId,  String taskTitle,  DateTime startedAt,  DateTime? endedAt,  bool wasCompleted,  int subtasksCheckedDuringFocus,  int? estimatedMinutes)?  $default,) {final _that = this;
switch (_that) {
case _FocusTaskRecord() when $default != null:
return $default(_that.taskId,_that.taskTitle,_that.startedAt,_that.endedAt,_that.wasCompleted,_that.subtasksCheckedDuringFocus,_that.estimatedMinutes);case _:
  return null;

}
}

}

/// @nodoc


class _FocusTaskRecord extends FocusTaskRecord {
  const _FocusTaskRecord({required this.taskId, required this.taskTitle, required this.startedAt, this.endedAt, this.wasCompleted = false, this.subtasksCheckedDuringFocus = 0, this.estimatedMinutes}): super._();
  

@override final  String taskId;
@override final  String taskTitle;
@override final  DateTime startedAt;
@override final  DateTime? endedAt;
@override@JsonKey() final  bool wasCompleted;
@override@JsonKey() final  int subtasksCheckedDuringFocus;
@override final  int? estimatedMinutes;

/// Create a copy of FocusTaskRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FocusTaskRecordCopyWith<_FocusTaskRecord> get copyWith => __$FocusTaskRecordCopyWithImpl<_FocusTaskRecord>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FocusTaskRecord&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskTitle, taskTitle) || other.taskTitle == taskTitle)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.wasCompleted, wasCompleted) || other.wasCompleted == wasCompleted)&&(identical(other.subtasksCheckedDuringFocus, subtasksCheckedDuringFocus) || other.subtasksCheckedDuringFocus == subtasksCheckedDuringFocus)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes));
}


@override
int get hashCode => Object.hash(runtimeType,taskId,taskTitle,startedAt,endedAt,wasCompleted,subtasksCheckedDuringFocus,estimatedMinutes);

@override
String toString() {
  return 'FocusTaskRecord(taskId: $taskId, taskTitle: $taskTitle, startedAt: $startedAt, endedAt: $endedAt, wasCompleted: $wasCompleted, subtasksCheckedDuringFocus: $subtasksCheckedDuringFocus, estimatedMinutes: $estimatedMinutes)';
}


}

/// @nodoc
abstract mixin class _$FocusTaskRecordCopyWith<$Res> implements $FocusTaskRecordCopyWith<$Res> {
  factory _$FocusTaskRecordCopyWith(_FocusTaskRecord value, $Res Function(_FocusTaskRecord) _then) = __$FocusTaskRecordCopyWithImpl;
@override @useResult
$Res call({
 String taskId, String taskTitle, DateTime startedAt, DateTime? endedAt, bool wasCompleted, int subtasksCheckedDuringFocus, int? estimatedMinutes
});




}
/// @nodoc
class __$FocusTaskRecordCopyWithImpl<$Res>
    implements _$FocusTaskRecordCopyWith<$Res> {
  __$FocusTaskRecordCopyWithImpl(this._self, this._then);

  final _FocusTaskRecord _self;
  final $Res Function(_FocusTaskRecord) _then;

/// Create a copy of FocusTaskRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? taskTitle = null,Object? startedAt = null,Object? endedAt = freezed,Object? wasCompleted = null,Object? subtasksCheckedDuringFocus = null,Object? estimatedMinutes = freezed,}) {
  return _then(_FocusTaskRecord(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskTitle: null == taskTitle ? _self.taskTitle : taskTitle // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,wasCompleted: null == wasCompleted ? _self.wasCompleted : wasCompleted // ignore: cast_nullable_to_non_nullable
as bool,subtasksCheckedDuringFocus: null == subtasksCheckedDuringFocus ? _self.subtasksCheckedDuringFocus : subtasksCheckedDuringFocus // ignore: cast_nullable_to_non_nullable
as int,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
