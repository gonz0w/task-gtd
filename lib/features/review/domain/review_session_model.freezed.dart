// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review_session_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReviewSessionModel {

 String get id; DateTime get startedAt; DateTime? get completedAt; int get currentStep; String get stepsCompleted; int get itemsProcessed; int get tasksCreated; int get projectsReviewed; int get tasksMoved;
/// Create a copy of ReviewSessionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewSessionModelCopyWith<ReviewSessionModel> get copyWith => _$ReviewSessionModelCopyWithImpl<ReviewSessionModel>(this as ReviewSessionModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewSessionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.currentStep, currentStep) || other.currentStep == currentStep)&&(identical(other.stepsCompleted, stepsCompleted) || other.stepsCompleted == stepsCompleted)&&(identical(other.itemsProcessed, itemsProcessed) || other.itemsProcessed == itemsProcessed)&&(identical(other.tasksCreated, tasksCreated) || other.tasksCreated == tasksCreated)&&(identical(other.projectsReviewed, projectsReviewed) || other.projectsReviewed == projectsReviewed)&&(identical(other.tasksMoved, tasksMoved) || other.tasksMoved == tasksMoved));
}


@override
int get hashCode => Object.hash(runtimeType,id,startedAt,completedAt,currentStep,stepsCompleted,itemsProcessed,tasksCreated,projectsReviewed,tasksMoved);

@override
String toString() {
  return 'ReviewSessionModel(id: $id, startedAt: $startedAt, completedAt: $completedAt, currentStep: $currentStep, stepsCompleted: $stepsCompleted, itemsProcessed: $itemsProcessed, tasksCreated: $tasksCreated, projectsReviewed: $projectsReviewed, tasksMoved: $tasksMoved)';
}


}

/// @nodoc
abstract mixin class $ReviewSessionModelCopyWith<$Res>  {
  factory $ReviewSessionModelCopyWith(ReviewSessionModel value, $Res Function(ReviewSessionModel) _then) = _$ReviewSessionModelCopyWithImpl;
@useResult
$Res call({
 String id, DateTime startedAt, DateTime? completedAt, int currentStep, String stepsCompleted, int itemsProcessed, int tasksCreated, int projectsReviewed, int tasksMoved
});




}
/// @nodoc
class _$ReviewSessionModelCopyWithImpl<$Res>
    implements $ReviewSessionModelCopyWith<$Res> {
  _$ReviewSessionModelCopyWithImpl(this._self, this._then);

  final ReviewSessionModel _self;
  final $Res Function(ReviewSessionModel) _then;

/// Create a copy of ReviewSessionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? startedAt = null,Object? completedAt = freezed,Object? currentStep = null,Object? stepsCompleted = null,Object? itemsProcessed = null,Object? tasksCreated = null,Object? projectsReviewed = null,Object? tasksMoved = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,currentStep: null == currentStep ? _self.currentStep : currentStep // ignore: cast_nullable_to_non_nullable
as int,stepsCompleted: null == stepsCompleted ? _self.stepsCompleted : stepsCompleted // ignore: cast_nullable_to_non_nullable
as String,itemsProcessed: null == itemsProcessed ? _self.itemsProcessed : itemsProcessed // ignore: cast_nullable_to_non_nullable
as int,tasksCreated: null == tasksCreated ? _self.tasksCreated : tasksCreated // ignore: cast_nullable_to_non_nullable
as int,projectsReviewed: null == projectsReviewed ? _self.projectsReviewed : projectsReviewed // ignore: cast_nullable_to_non_nullable
as int,tasksMoved: null == tasksMoved ? _self.tasksMoved : tasksMoved // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewSessionModel].
extension ReviewSessionModelPatterns on ReviewSessionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewSessionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewSessionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewSessionModel value)  $default,){
final _that = this;
switch (_that) {
case _ReviewSessionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewSessionModel value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewSessionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime startedAt,  DateTime? completedAt,  int currentStep,  String stepsCompleted,  int itemsProcessed,  int tasksCreated,  int projectsReviewed,  int tasksMoved)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewSessionModel() when $default != null:
return $default(_that.id,_that.startedAt,_that.completedAt,_that.currentStep,_that.stepsCompleted,_that.itemsProcessed,_that.tasksCreated,_that.projectsReviewed,_that.tasksMoved);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime startedAt,  DateTime? completedAt,  int currentStep,  String stepsCompleted,  int itemsProcessed,  int tasksCreated,  int projectsReviewed,  int tasksMoved)  $default,) {final _that = this;
switch (_that) {
case _ReviewSessionModel():
return $default(_that.id,_that.startedAt,_that.completedAt,_that.currentStep,_that.stepsCompleted,_that.itemsProcessed,_that.tasksCreated,_that.projectsReviewed,_that.tasksMoved);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime startedAt,  DateTime? completedAt,  int currentStep,  String stepsCompleted,  int itemsProcessed,  int tasksCreated,  int projectsReviewed,  int tasksMoved)?  $default,) {final _that = this;
switch (_that) {
case _ReviewSessionModel() when $default != null:
return $default(_that.id,_that.startedAt,_that.completedAt,_that.currentStep,_that.stepsCompleted,_that.itemsProcessed,_that.tasksCreated,_that.projectsReviewed,_that.tasksMoved);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewSessionModel extends ReviewSessionModel {
  const _ReviewSessionModel({required this.id, required this.startedAt, this.completedAt, this.currentStep = 0, this.stepsCompleted = '', this.itemsProcessed = 0, this.tasksCreated = 0, this.projectsReviewed = 0, this.tasksMoved = 0}): super._();
  

@override final  String id;
@override final  DateTime startedAt;
@override final  DateTime? completedAt;
@override@JsonKey() final  int currentStep;
@override@JsonKey() final  String stepsCompleted;
@override@JsonKey() final  int itemsProcessed;
@override@JsonKey() final  int tasksCreated;
@override@JsonKey() final  int projectsReviewed;
@override@JsonKey() final  int tasksMoved;

/// Create a copy of ReviewSessionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewSessionModelCopyWith<_ReviewSessionModel> get copyWith => __$ReviewSessionModelCopyWithImpl<_ReviewSessionModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewSessionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.currentStep, currentStep) || other.currentStep == currentStep)&&(identical(other.stepsCompleted, stepsCompleted) || other.stepsCompleted == stepsCompleted)&&(identical(other.itemsProcessed, itemsProcessed) || other.itemsProcessed == itemsProcessed)&&(identical(other.tasksCreated, tasksCreated) || other.tasksCreated == tasksCreated)&&(identical(other.projectsReviewed, projectsReviewed) || other.projectsReviewed == projectsReviewed)&&(identical(other.tasksMoved, tasksMoved) || other.tasksMoved == tasksMoved));
}


@override
int get hashCode => Object.hash(runtimeType,id,startedAt,completedAt,currentStep,stepsCompleted,itemsProcessed,tasksCreated,projectsReviewed,tasksMoved);

@override
String toString() {
  return 'ReviewSessionModel(id: $id, startedAt: $startedAt, completedAt: $completedAt, currentStep: $currentStep, stepsCompleted: $stepsCompleted, itemsProcessed: $itemsProcessed, tasksCreated: $tasksCreated, projectsReviewed: $projectsReviewed, tasksMoved: $tasksMoved)';
}


}

/// @nodoc
abstract mixin class _$ReviewSessionModelCopyWith<$Res> implements $ReviewSessionModelCopyWith<$Res> {
  factory _$ReviewSessionModelCopyWith(_ReviewSessionModel value, $Res Function(_ReviewSessionModel) _then) = __$ReviewSessionModelCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime startedAt, DateTime? completedAt, int currentStep, String stepsCompleted, int itemsProcessed, int tasksCreated, int projectsReviewed, int tasksMoved
});




}
/// @nodoc
class __$ReviewSessionModelCopyWithImpl<$Res>
    implements _$ReviewSessionModelCopyWith<$Res> {
  __$ReviewSessionModelCopyWithImpl(this._self, this._then);

  final _ReviewSessionModel _self;
  final $Res Function(_ReviewSessionModel) _then;

/// Create a copy of ReviewSessionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? startedAt = null,Object? completedAt = freezed,Object? currentStep = null,Object? stepsCompleted = null,Object? itemsProcessed = null,Object? tasksCreated = null,Object? projectsReviewed = null,Object? tasksMoved = null,}) {
  return _then(_ReviewSessionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,currentStep: null == currentStep ? _self.currentStep : currentStep // ignore: cast_nullable_to_non_nullable
as int,stepsCompleted: null == stepsCompleted ? _self.stepsCompleted : stepsCompleted // ignore: cast_nullable_to_non_nullable
as String,itemsProcessed: null == itemsProcessed ? _self.itemsProcessed : itemsProcessed // ignore: cast_nullable_to_non_nullable
as int,tasksCreated: null == tasksCreated ? _self.tasksCreated : tasksCreated // ignore: cast_nullable_to_non_nullable
as int,projectsReviewed: null == projectsReviewed ? _self.projectsReviewed : projectsReviewed // ignore: cast_nullable_to_non_nullable
as int,tasksMoved: null == tasksMoved ? _self.tasksMoved : tasksMoved // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
