// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project_health.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProjectHealth {

 String get projectId; String get projectName;/// Whether the project has at least one active next action.
 bool get hasNextAction;/// Total task count in the project.
 int get totalTasks;/// Completed task count in the project.
 int get completedTasks;/// Days since any task in the project was last modified/completed.
/// 0 if active (modified today).
 int get stalledDays;/// Whether any task was modified in the last 7 days.
 bool get isRecentlyActive;
/// Create a copy of ProjectHealth
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectHealthCopyWith<ProjectHealth> get copyWith => _$ProjectHealthCopyWithImpl<ProjectHealth>(this as ProjectHealth, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectHealth&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.projectName, projectName) || other.projectName == projectName)&&(identical(other.hasNextAction, hasNextAction) || other.hasNextAction == hasNextAction)&&(identical(other.totalTasks, totalTasks) || other.totalTasks == totalTasks)&&(identical(other.completedTasks, completedTasks) || other.completedTasks == completedTasks)&&(identical(other.stalledDays, stalledDays) || other.stalledDays == stalledDays)&&(identical(other.isRecentlyActive, isRecentlyActive) || other.isRecentlyActive == isRecentlyActive));
}


@override
int get hashCode => Object.hash(runtimeType,projectId,projectName,hasNextAction,totalTasks,completedTasks,stalledDays,isRecentlyActive);

@override
String toString() {
  return 'ProjectHealth(projectId: $projectId, projectName: $projectName, hasNextAction: $hasNextAction, totalTasks: $totalTasks, completedTasks: $completedTasks, stalledDays: $stalledDays, isRecentlyActive: $isRecentlyActive)';
}


}

/// @nodoc
abstract mixin class $ProjectHealthCopyWith<$Res>  {
  factory $ProjectHealthCopyWith(ProjectHealth value, $Res Function(ProjectHealth) _then) = _$ProjectHealthCopyWithImpl;
@useResult
$Res call({
 String projectId, String projectName, bool hasNextAction, int totalTasks, int completedTasks, int stalledDays, bool isRecentlyActive
});




}
/// @nodoc
class _$ProjectHealthCopyWithImpl<$Res>
    implements $ProjectHealthCopyWith<$Res> {
  _$ProjectHealthCopyWithImpl(this._self, this._then);

  final ProjectHealth _self;
  final $Res Function(ProjectHealth) _then;

/// Create a copy of ProjectHealth
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? projectId = null,Object? projectName = null,Object? hasNextAction = null,Object? totalTasks = null,Object? completedTasks = null,Object? stalledDays = null,Object? isRecentlyActive = null,}) {
  return _then(_self.copyWith(
projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,projectName: null == projectName ? _self.projectName : projectName // ignore: cast_nullable_to_non_nullable
as String,hasNextAction: null == hasNextAction ? _self.hasNextAction : hasNextAction // ignore: cast_nullable_to_non_nullable
as bool,totalTasks: null == totalTasks ? _self.totalTasks : totalTasks // ignore: cast_nullable_to_non_nullable
as int,completedTasks: null == completedTasks ? _self.completedTasks : completedTasks // ignore: cast_nullable_to_non_nullable
as int,stalledDays: null == stalledDays ? _self.stalledDays : stalledDays // ignore: cast_nullable_to_non_nullable
as int,isRecentlyActive: null == isRecentlyActive ? _self.isRecentlyActive : isRecentlyActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectHealth].
extension ProjectHealthPatterns on ProjectHealth {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectHealth value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectHealth() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectHealth value)  $default,){
final _that = this;
switch (_that) {
case _ProjectHealth():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectHealth value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectHealth() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String projectId,  String projectName,  bool hasNextAction,  int totalTasks,  int completedTasks,  int stalledDays,  bool isRecentlyActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectHealth() when $default != null:
return $default(_that.projectId,_that.projectName,_that.hasNextAction,_that.totalTasks,_that.completedTasks,_that.stalledDays,_that.isRecentlyActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String projectId,  String projectName,  bool hasNextAction,  int totalTasks,  int completedTasks,  int stalledDays,  bool isRecentlyActive)  $default,) {final _that = this;
switch (_that) {
case _ProjectHealth():
return $default(_that.projectId,_that.projectName,_that.hasNextAction,_that.totalTasks,_that.completedTasks,_that.stalledDays,_that.isRecentlyActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String projectId,  String projectName,  bool hasNextAction,  int totalTasks,  int completedTasks,  int stalledDays,  bool isRecentlyActive)?  $default,) {final _that = this;
switch (_that) {
case _ProjectHealth() when $default != null:
return $default(_that.projectId,_that.projectName,_that.hasNextAction,_that.totalTasks,_that.completedTasks,_that.stalledDays,_that.isRecentlyActive);case _:
  return null;

}
}

}

/// @nodoc


class _ProjectHealth extends ProjectHealth {
  const _ProjectHealth({required this.projectId, required this.projectName, required this.hasNextAction, this.totalTasks = 0, this.completedTasks = 0, this.stalledDays = 0, this.isRecentlyActive = true}): super._();
  

@override final  String projectId;
@override final  String projectName;
/// Whether the project has at least one active next action.
@override final  bool hasNextAction;
/// Total task count in the project.
@override@JsonKey() final  int totalTasks;
/// Completed task count in the project.
@override@JsonKey() final  int completedTasks;
/// Days since any task in the project was last modified/completed.
/// 0 if active (modified today).
@override@JsonKey() final  int stalledDays;
/// Whether any task was modified in the last 7 days.
@override@JsonKey() final  bool isRecentlyActive;

/// Create a copy of ProjectHealth
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectHealthCopyWith<_ProjectHealth> get copyWith => __$ProjectHealthCopyWithImpl<_ProjectHealth>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectHealth&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.projectName, projectName) || other.projectName == projectName)&&(identical(other.hasNextAction, hasNextAction) || other.hasNextAction == hasNextAction)&&(identical(other.totalTasks, totalTasks) || other.totalTasks == totalTasks)&&(identical(other.completedTasks, completedTasks) || other.completedTasks == completedTasks)&&(identical(other.stalledDays, stalledDays) || other.stalledDays == stalledDays)&&(identical(other.isRecentlyActive, isRecentlyActive) || other.isRecentlyActive == isRecentlyActive));
}


@override
int get hashCode => Object.hash(runtimeType,projectId,projectName,hasNextAction,totalTasks,completedTasks,stalledDays,isRecentlyActive);

@override
String toString() {
  return 'ProjectHealth(projectId: $projectId, projectName: $projectName, hasNextAction: $hasNextAction, totalTasks: $totalTasks, completedTasks: $completedTasks, stalledDays: $stalledDays, isRecentlyActive: $isRecentlyActive)';
}


}

/// @nodoc
abstract mixin class _$ProjectHealthCopyWith<$Res> implements $ProjectHealthCopyWith<$Res> {
  factory _$ProjectHealthCopyWith(_ProjectHealth value, $Res Function(_ProjectHealth) _then) = __$ProjectHealthCopyWithImpl;
@override @useResult
$Res call({
 String projectId, String projectName, bool hasNextAction, int totalTasks, int completedTasks, int stalledDays, bool isRecentlyActive
});




}
/// @nodoc
class __$ProjectHealthCopyWithImpl<$Res>
    implements _$ProjectHealthCopyWith<$Res> {
  __$ProjectHealthCopyWithImpl(this._self, this._then);

  final _ProjectHealth _self;
  final $Res Function(_ProjectHealth) _then;

/// Create a copy of ProjectHealth
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? projectId = null,Object? projectName = null,Object? hasNextAction = null,Object? totalTasks = null,Object? completedTasks = null,Object? stalledDays = null,Object? isRecentlyActive = null,}) {
  return _then(_ProjectHealth(
projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String,projectName: null == projectName ? _self.projectName : projectName // ignore: cast_nullable_to_non_nullable
as String,hasNextAction: null == hasNextAction ? _self.hasNextAction : hasNextAction // ignore: cast_nullable_to_non_nullable
as bool,totalTasks: null == totalTasks ? _self.totalTasks : totalTasks // ignore: cast_nullable_to_non_nullable
as int,completedTasks: null == completedTasks ? _self.completedTasks : completedTasks // ignore: cast_nullable_to_non_nullable
as int,stalledDays: null == stalledDays ? _self.stalledDays : stalledDays // ignore: cast_nullable_to_non_nullable
as int,isRecentlyActive: null == isRecentlyActive ? _self.isRecentlyActive : isRecentlyActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
