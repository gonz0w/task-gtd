// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'focus_session_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FocusSessionState {

 DateTime get startTime;/// ABSOLUTE end time — the source of truth for remaining time.
 DateTime get endTime; bool get isPaused;/// Currently active task ID (null = no task selected).
 String? get currentTaskId;/// Energy level for the session: 'high', 'medium', or 'low'.
 String get energyLevel;/// Original selected duration for summary display.
 int get selectedDurationMinutes;/// History of tasks worked on during this session.
 List<FocusTaskRecord> get taskHistory;/// Stored when pausing: the remaining duration at pause time.
/// Resume reconstructs endTime from `DateTime.now() + pausedRemaining`.
 Duration? get pausedRemaining;/// Number of tasks marked as completed during this session.
 int get tasksCompleted;/// Number of subtasks checked off during this session.
 int get subtasksCheckedOff;
/// Create a copy of FocusSessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FocusSessionStateCopyWith<FocusSessionState> get copyWith => _$FocusSessionStateCopyWithImpl<FocusSessionState>(this as FocusSessionState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FocusSessionState&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isPaused, isPaused) || other.isPaused == isPaused)&&(identical(other.currentTaskId, currentTaskId) || other.currentTaskId == currentTaskId)&&(identical(other.energyLevel, energyLevel) || other.energyLevel == energyLevel)&&(identical(other.selectedDurationMinutes, selectedDurationMinutes) || other.selectedDurationMinutes == selectedDurationMinutes)&&const DeepCollectionEquality().equals(other.taskHistory, taskHistory)&&(identical(other.pausedRemaining, pausedRemaining) || other.pausedRemaining == pausedRemaining)&&(identical(other.tasksCompleted, tasksCompleted) || other.tasksCompleted == tasksCompleted)&&(identical(other.subtasksCheckedOff, subtasksCheckedOff) || other.subtasksCheckedOff == subtasksCheckedOff));
}


@override
int get hashCode => Object.hash(runtimeType,startTime,endTime,isPaused,currentTaskId,energyLevel,selectedDurationMinutes,const DeepCollectionEquality().hash(taskHistory),pausedRemaining,tasksCompleted,subtasksCheckedOff);

@override
String toString() {
  return 'FocusSessionState(startTime: $startTime, endTime: $endTime, isPaused: $isPaused, currentTaskId: $currentTaskId, energyLevel: $energyLevel, selectedDurationMinutes: $selectedDurationMinutes, taskHistory: $taskHistory, pausedRemaining: $pausedRemaining, tasksCompleted: $tasksCompleted, subtasksCheckedOff: $subtasksCheckedOff)';
}


}

/// @nodoc
abstract mixin class $FocusSessionStateCopyWith<$Res>  {
  factory $FocusSessionStateCopyWith(FocusSessionState value, $Res Function(FocusSessionState) _then) = _$FocusSessionStateCopyWithImpl;
@useResult
$Res call({
 DateTime startTime, DateTime endTime, bool isPaused, String? currentTaskId, String energyLevel, int selectedDurationMinutes, List<FocusTaskRecord> taskHistory, Duration? pausedRemaining, int tasksCompleted, int subtasksCheckedOff
});




}
/// @nodoc
class _$FocusSessionStateCopyWithImpl<$Res>
    implements $FocusSessionStateCopyWith<$Res> {
  _$FocusSessionStateCopyWithImpl(this._self, this._then);

  final FocusSessionState _self;
  final $Res Function(FocusSessionState) _then;

/// Create a copy of FocusSessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startTime = null,Object? endTime = null,Object? isPaused = null,Object? currentTaskId = freezed,Object? energyLevel = null,Object? selectedDurationMinutes = null,Object? taskHistory = null,Object? pausedRemaining = freezed,Object? tasksCompleted = null,Object? subtasksCheckedOff = null,}) {
  return _then(_self.copyWith(
startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,currentTaskId: freezed == currentTaskId ? _self.currentTaskId : currentTaskId // ignore: cast_nullable_to_non_nullable
as String?,energyLevel: null == energyLevel ? _self.energyLevel : energyLevel // ignore: cast_nullable_to_non_nullable
as String,selectedDurationMinutes: null == selectedDurationMinutes ? _self.selectedDurationMinutes : selectedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,taskHistory: null == taskHistory ? _self.taskHistory : taskHistory // ignore: cast_nullable_to_non_nullable
as List<FocusTaskRecord>,pausedRemaining: freezed == pausedRemaining ? _self.pausedRemaining : pausedRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,tasksCompleted: null == tasksCompleted ? _self.tasksCompleted : tasksCompleted // ignore: cast_nullable_to_non_nullable
as int,subtasksCheckedOff: null == subtasksCheckedOff ? _self.subtasksCheckedOff : subtasksCheckedOff // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FocusSessionState].
extension FocusSessionStatePatterns on FocusSessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FocusSessionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FocusSessionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FocusSessionState value)  $default,){
final _that = this;
switch (_that) {
case _FocusSessionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FocusSessionState value)?  $default,){
final _that = this;
switch (_that) {
case _FocusSessionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime startTime,  DateTime endTime,  bool isPaused,  String? currentTaskId,  String energyLevel,  int selectedDurationMinutes,  List<FocusTaskRecord> taskHistory,  Duration? pausedRemaining,  int tasksCompleted,  int subtasksCheckedOff)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FocusSessionState() when $default != null:
return $default(_that.startTime,_that.endTime,_that.isPaused,_that.currentTaskId,_that.energyLevel,_that.selectedDurationMinutes,_that.taskHistory,_that.pausedRemaining,_that.tasksCompleted,_that.subtasksCheckedOff);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime startTime,  DateTime endTime,  bool isPaused,  String? currentTaskId,  String energyLevel,  int selectedDurationMinutes,  List<FocusTaskRecord> taskHistory,  Duration? pausedRemaining,  int tasksCompleted,  int subtasksCheckedOff)  $default,) {final _that = this;
switch (_that) {
case _FocusSessionState():
return $default(_that.startTime,_that.endTime,_that.isPaused,_that.currentTaskId,_that.energyLevel,_that.selectedDurationMinutes,_that.taskHistory,_that.pausedRemaining,_that.tasksCompleted,_that.subtasksCheckedOff);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime startTime,  DateTime endTime,  bool isPaused,  String? currentTaskId,  String energyLevel,  int selectedDurationMinutes,  List<FocusTaskRecord> taskHistory,  Duration? pausedRemaining,  int tasksCompleted,  int subtasksCheckedOff)?  $default,) {final _that = this;
switch (_that) {
case _FocusSessionState() when $default != null:
return $default(_that.startTime,_that.endTime,_that.isPaused,_that.currentTaskId,_that.energyLevel,_that.selectedDurationMinutes,_that.taskHistory,_that.pausedRemaining,_that.tasksCompleted,_that.subtasksCheckedOff);case _:
  return null;

}
}

}

/// @nodoc


class _FocusSessionState extends FocusSessionState {
  const _FocusSessionState({required this.startTime, required this.endTime, required this.isPaused, required this.currentTaskId, required this.energyLevel, required this.selectedDurationMinutes, required final  List<FocusTaskRecord> taskHistory, this.pausedRemaining, this.tasksCompleted = 0, this.subtasksCheckedOff = 0}): _taskHistory = taskHistory,super._();
  

@override final  DateTime startTime;
/// ABSOLUTE end time — the source of truth for remaining time.
@override final  DateTime endTime;
@override final  bool isPaused;
/// Currently active task ID (null = no task selected).
@override final  String? currentTaskId;
/// Energy level for the session: 'high', 'medium', or 'low'.
@override final  String energyLevel;
/// Original selected duration for summary display.
@override final  int selectedDurationMinutes;
/// History of tasks worked on during this session.
 final  List<FocusTaskRecord> _taskHistory;
/// History of tasks worked on during this session.
@override List<FocusTaskRecord> get taskHistory {
  if (_taskHistory is EqualUnmodifiableListView) return _taskHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_taskHistory);
}

/// Stored when pausing: the remaining duration at pause time.
/// Resume reconstructs endTime from `DateTime.now() + pausedRemaining`.
@override final  Duration? pausedRemaining;
/// Number of tasks marked as completed during this session.
@override@JsonKey() final  int tasksCompleted;
/// Number of subtasks checked off during this session.
@override@JsonKey() final  int subtasksCheckedOff;

/// Create a copy of FocusSessionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FocusSessionStateCopyWith<_FocusSessionState> get copyWith => __$FocusSessionStateCopyWithImpl<_FocusSessionState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FocusSessionState&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isPaused, isPaused) || other.isPaused == isPaused)&&(identical(other.currentTaskId, currentTaskId) || other.currentTaskId == currentTaskId)&&(identical(other.energyLevel, energyLevel) || other.energyLevel == energyLevel)&&(identical(other.selectedDurationMinutes, selectedDurationMinutes) || other.selectedDurationMinutes == selectedDurationMinutes)&&const DeepCollectionEquality().equals(other._taskHistory, _taskHistory)&&(identical(other.pausedRemaining, pausedRemaining) || other.pausedRemaining == pausedRemaining)&&(identical(other.tasksCompleted, tasksCompleted) || other.tasksCompleted == tasksCompleted)&&(identical(other.subtasksCheckedOff, subtasksCheckedOff) || other.subtasksCheckedOff == subtasksCheckedOff));
}


@override
int get hashCode => Object.hash(runtimeType,startTime,endTime,isPaused,currentTaskId,energyLevel,selectedDurationMinutes,const DeepCollectionEquality().hash(_taskHistory),pausedRemaining,tasksCompleted,subtasksCheckedOff);

@override
String toString() {
  return 'FocusSessionState(startTime: $startTime, endTime: $endTime, isPaused: $isPaused, currentTaskId: $currentTaskId, energyLevel: $energyLevel, selectedDurationMinutes: $selectedDurationMinutes, taskHistory: $taskHistory, pausedRemaining: $pausedRemaining, tasksCompleted: $tasksCompleted, subtasksCheckedOff: $subtasksCheckedOff)';
}


}

/// @nodoc
abstract mixin class _$FocusSessionStateCopyWith<$Res> implements $FocusSessionStateCopyWith<$Res> {
  factory _$FocusSessionStateCopyWith(_FocusSessionState value, $Res Function(_FocusSessionState) _then) = __$FocusSessionStateCopyWithImpl;
@override @useResult
$Res call({
 DateTime startTime, DateTime endTime, bool isPaused, String? currentTaskId, String energyLevel, int selectedDurationMinutes, List<FocusTaskRecord> taskHistory, Duration? pausedRemaining, int tasksCompleted, int subtasksCheckedOff
});




}
/// @nodoc
class __$FocusSessionStateCopyWithImpl<$Res>
    implements _$FocusSessionStateCopyWith<$Res> {
  __$FocusSessionStateCopyWithImpl(this._self, this._then);

  final _FocusSessionState _self;
  final $Res Function(_FocusSessionState) _then;

/// Create a copy of FocusSessionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startTime = null,Object? endTime = null,Object? isPaused = null,Object? currentTaskId = freezed,Object? energyLevel = null,Object? selectedDurationMinutes = null,Object? taskHistory = null,Object? pausedRemaining = freezed,Object? tasksCompleted = null,Object? subtasksCheckedOff = null,}) {
  return _then(_FocusSessionState(
startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,currentTaskId: freezed == currentTaskId ? _self.currentTaskId : currentTaskId // ignore: cast_nullable_to_non_nullable
as String?,energyLevel: null == energyLevel ? _self.energyLevel : energyLevel // ignore: cast_nullable_to_non_nullable
as String,selectedDurationMinutes: null == selectedDurationMinutes ? _self.selectedDurationMinutes : selectedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,taskHistory: null == taskHistory ? _self._taskHistory : taskHistory // ignore: cast_nullable_to_non_nullable
as List<FocusTaskRecord>,pausedRemaining: freezed == pausedRemaining ? _self.pausedRemaining : pausedRemaining // ignore: cast_nullable_to_non_nullable
as Duration?,tasksCompleted: null == tasksCompleted ? _self.tasksCompleted : tasksCompleted // ignore: cast_nullable_to_non_nullable
as int,subtasksCheckedOff: null == subtasksCheckedOff ? _self.subtasksCheckedOff : subtasksCheckedOff // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
