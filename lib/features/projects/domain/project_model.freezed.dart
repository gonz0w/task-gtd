// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProjectModel {

 String get id; String get name; String get notes; String? get areaId; int get sortOrder; DateTime get createdAt;/// Optional pinned Next Action task ID.
/// When set and the task is still incomplete, overrides auto-detection.
 String? get pinnedNextActionId;/// Computed total task count (from DAO join).
 int get taskCount;/// Computed completed task count (from DAO join).
 int get completedCount;
/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectModelCopyWith<ProjectModel> get copyWith => _$ProjectModelCopyWithImpl<ProjectModel>(this as ProjectModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.areaId, areaId) || other.areaId == areaId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.pinnedNextActionId, pinnedNextActionId) || other.pinnedNextActionId == pinnedNextActionId)&&(identical(other.taskCount, taskCount) || other.taskCount == taskCount)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,notes,areaId,sortOrder,createdAt,pinnedNextActionId,taskCount,completedCount);

@override
String toString() {
  return 'ProjectModel(id: $id, name: $name, notes: $notes, areaId: $areaId, sortOrder: $sortOrder, createdAt: $createdAt, pinnedNextActionId: $pinnedNextActionId, taskCount: $taskCount, completedCount: $completedCount)';
}


}

/// @nodoc
abstract mixin class $ProjectModelCopyWith<$Res>  {
  factory $ProjectModelCopyWith(ProjectModel value, $Res Function(ProjectModel) _then) = _$ProjectModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String notes, String? areaId, int sortOrder, DateTime createdAt, String? pinnedNextActionId, int taskCount, int completedCount
});




}
/// @nodoc
class _$ProjectModelCopyWithImpl<$Res>
    implements $ProjectModelCopyWith<$Res> {
  _$ProjectModelCopyWithImpl(this._self, this._then);

  final ProjectModel _self;
  final $Res Function(ProjectModel) _then;

/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? notes = null,Object? areaId = freezed,Object? sortOrder = null,Object? createdAt = null,Object? pinnedNextActionId = freezed,Object? taskCount = null,Object? completedCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,areaId: freezed == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,pinnedNextActionId: freezed == pinnedNextActionId ? _self.pinnedNextActionId : pinnedNextActionId // ignore: cast_nullable_to_non_nullable
as String?,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectModel].
extension ProjectModelPatterns on ProjectModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectModel value)  $default,){
final _that = this;
switch (_that) {
case _ProjectModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String notes,  String? areaId,  int sortOrder,  DateTime createdAt,  String? pinnedNextActionId,  int taskCount,  int completedCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
return $default(_that.id,_that.name,_that.notes,_that.areaId,_that.sortOrder,_that.createdAt,_that.pinnedNextActionId,_that.taskCount,_that.completedCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String notes,  String? areaId,  int sortOrder,  DateTime createdAt,  String? pinnedNextActionId,  int taskCount,  int completedCount)  $default,) {final _that = this;
switch (_that) {
case _ProjectModel():
return $default(_that.id,_that.name,_that.notes,_that.areaId,_that.sortOrder,_that.createdAt,_that.pinnedNextActionId,_that.taskCount,_that.completedCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String notes,  String? areaId,  int sortOrder,  DateTime createdAt,  String? pinnedNextActionId,  int taskCount,  int completedCount)?  $default,) {final _that = this;
switch (_that) {
case _ProjectModel() when $default != null:
return $default(_that.id,_that.name,_that.notes,_that.areaId,_that.sortOrder,_that.createdAt,_that.pinnedNextActionId,_that.taskCount,_that.completedCount);case _:
  return null;

}
}

}

/// @nodoc


class _ProjectModel implements ProjectModel {
  const _ProjectModel({required this.id, required this.name, this.notes = '', this.areaId, this.sortOrder = 0, required this.createdAt, this.pinnedNextActionId, this.taskCount = 0, this.completedCount = 0});
  

@override final  String id;
@override final  String name;
@override@JsonKey() final  String notes;
@override final  String? areaId;
@override@JsonKey() final  int sortOrder;
@override final  DateTime createdAt;
/// Optional pinned Next Action task ID.
/// When set and the task is still incomplete, overrides auto-detection.
@override final  String? pinnedNextActionId;
/// Computed total task count (from DAO join).
@override@JsonKey() final  int taskCount;
/// Computed completed task count (from DAO join).
@override@JsonKey() final  int completedCount;

/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectModelCopyWith<_ProjectModel> get copyWith => __$ProjectModelCopyWithImpl<_ProjectModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.areaId, areaId) || other.areaId == areaId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.pinnedNextActionId, pinnedNextActionId) || other.pinnedNextActionId == pinnedNextActionId)&&(identical(other.taskCount, taskCount) || other.taskCount == taskCount)&&(identical(other.completedCount, completedCount) || other.completedCount == completedCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,notes,areaId,sortOrder,createdAt,pinnedNextActionId,taskCount,completedCount);

@override
String toString() {
  return 'ProjectModel(id: $id, name: $name, notes: $notes, areaId: $areaId, sortOrder: $sortOrder, createdAt: $createdAt, pinnedNextActionId: $pinnedNextActionId, taskCount: $taskCount, completedCount: $completedCount)';
}


}

/// @nodoc
abstract mixin class _$ProjectModelCopyWith<$Res> implements $ProjectModelCopyWith<$Res> {
  factory _$ProjectModelCopyWith(_ProjectModel value, $Res Function(_ProjectModel) _then) = __$ProjectModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String notes, String? areaId, int sortOrder, DateTime createdAt, String? pinnedNextActionId, int taskCount, int completedCount
});




}
/// @nodoc
class __$ProjectModelCopyWithImpl<$Res>
    implements _$ProjectModelCopyWith<$Res> {
  __$ProjectModelCopyWithImpl(this._self, this._then);

  final _ProjectModel _self;
  final $Res Function(_ProjectModel) _then;

/// Create a copy of ProjectModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? notes = null,Object? areaId = freezed,Object? sortOrder = null,Object? createdAt = null,Object? pinnedNextActionId = freezed,Object? taskCount = null,Object? completedCount = null,}) {
  return _then(_ProjectModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,areaId: freezed == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,pinnedNextActionId: freezed == pinnedNextActionId ? _self.pinnedNextActionId : pinnedNextActionId // ignore: cast_nullable_to_non_nullable
as String?,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,completedCount: null == completedCount ? _self.completedCount : completedCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
