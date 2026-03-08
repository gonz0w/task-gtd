// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TaskModel {

 String get id; String get title; DateTime get createdAt; String get notes; String get notesFormat; DateTime? get dueDate; DateTime? get deferDate; int get sortOrder; bool get isCompleted; DateTime? get completedAt;/// Optional FK to parent project.
 String? get projectId;/// Optional FK to GTD context.
 String? get contextId;/// GTD status: inbox, next_action, someday, waiting_for, reference, trash.
 String get status;/// Person the task is delegated to (for waiting_for status).
 String? get waitingForPerson;/// Date the task was delegated (for waiting_for status).
 DateTime? get waitingForDate;/// RRULE string (RFC 5545) for recurring tasks.
 String? get recurrenceRule;/// Recurrence type: 'fixed' or 'after_completion'.
 String? get recurrenceType;/// Eisenhower quadrant: q1 (Do First), q2 (Schedule), q3 (Delegate),
/// q4 (Drop). Defaults to Q2.
 String get eisenhowerQuadrant;/// Energy level required: 'high', 'medium', 'low'. Null = unset.
 String? get energyLevel;/// Estimated time in minutes. Null = unset.
 int? get estimatedMinutes;/// Subtask summary (computed, not stored on task row).
 int get subtaskCount;/// Completed subtask count (computed, not stored on task row).
 int get subtaskCompleted;
/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskModelCopyWith<TaskModel> get copyWith => _$TaskModelCopyWithImpl<TaskModel>(this as TaskModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.notesFormat, notesFormat) || other.notesFormat == notesFormat)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.deferDate, deferDate) || other.deferDate == deferDate)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.contextId, contextId) || other.contextId == contextId)&&(identical(other.status, status) || other.status == status)&&(identical(other.waitingForPerson, waitingForPerson) || other.waitingForPerson == waitingForPerson)&&(identical(other.waitingForDate, waitingForDate) || other.waitingForDate == waitingForDate)&&(identical(other.recurrenceRule, recurrenceRule) || other.recurrenceRule == recurrenceRule)&&(identical(other.recurrenceType, recurrenceType) || other.recurrenceType == recurrenceType)&&(identical(other.eisenhowerQuadrant, eisenhowerQuadrant) || other.eisenhowerQuadrant == eisenhowerQuadrant)&&(identical(other.energyLevel, energyLevel) || other.energyLevel == energyLevel)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.subtaskCount, subtaskCount) || other.subtaskCount == subtaskCount)&&(identical(other.subtaskCompleted, subtaskCompleted) || other.subtaskCompleted == subtaskCompleted));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,title,createdAt,notes,notesFormat,dueDate,deferDate,sortOrder,isCompleted,completedAt,projectId,contextId,status,waitingForPerson,waitingForDate,recurrenceRule,recurrenceType,eisenhowerQuadrant,energyLevel,estimatedMinutes,subtaskCount,subtaskCompleted]);

@override
String toString() {
  return 'TaskModel(id: $id, title: $title, createdAt: $createdAt, notes: $notes, notesFormat: $notesFormat, dueDate: $dueDate, deferDate: $deferDate, sortOrder: $sortOrder, isCompleted: $isCompleted, completedAt: $completedAt, projectId: $projectId, contextId: $contextId, status: $status, waitingForPerson: $waitingForPerson, waitingForDate: $waitingForDate, recurrenceRule: $recurrenceRule, recurrenceType: $recurrenceType, eisenhowerQuadrant: $eisenhowerQuadrant, energyLevel: $energyLevel, estimatedMinutes: $estimatedMinutes, subtaskCount: $subtaskCount, subtaskCompleted: $subtaskCompleted)';
}


}

/// @nodoc
abstract mixin class $TaskModelCopyWith<$Res>  {
  factory $TaskModelCopyWith(TaskModel value, $Res Function(TaskModel) _then) = _$TaskModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime createdAt, String notes, String notesFormat, DateTime? dueDate, DateTime? deferDate, int sortOrder, bool isCompleted, DateTime? completedAt, String? projectId, String? contextId, String status, String? waitingForPerson, DateTime? waitingForDate, String? recurrenceRule, String? recurrenceType, String eisenhowerQuadrant, String? energyLevel, int? estimatedMinutes, int subtaskCount, int subtaskCompleted
});




}
/// @nodoc
class _$TaskModelCopyWithImpl<$Res>
    implements $TaskModelCopyWith<$Res> {
  _$TaskModelCopyWithImpl(this._self, this._then);

  final TaskModel _self;
  final $Res Function(TaskModel) _then;

/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? notes = null,Object? notesFormat = null,Object? dueDate = freezed,Object? deferDate = freezed,Object? sortOrder = null,Object? isCompleted = null,Object? completedAt = freezed,Object? projectId = freezed,Object? contextId = freezed,Object? status = null,Object? waitingForPerson = freezed,Object? waitingForDate = freezed,Object? recurrenceRule = freezed,Object? recurrenceType = freezed,Object? eisenhowerQuadrant = null,Object? energyLevel = freezed,Object? estimatedMinutes = freezed,Object? subtaskCount = null,Object? subtaskCompleted = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,notesFormat: null == notesFormat ? _self.notesFormat : notesFormat // ignore: cast_nullable_to_non_nullable
as String,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,deferDate: freezed == deferDate ? _self.deferDate : deferDate // ignore: cast_nullable_to_non_nullable
as DateTime?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,waitingForPerson: freezed == waitingForPerson ? _self.waitingForPerson : waitingForPerson // ignore: cast_nullable_to_non_nullable
as String?,waitingForDate: freezed == waitingForDate ? _self.waitingForDate : waitingForDate // ignore: cast_nullable_to_non_nullable
as DateTime?,recurrenceRule: freezed == recurrenceRule ? _self.recurrenceRule : recurrenceRule // ignore: cast_nullable_to_non_nullable
as String?,recurrenceType: freezed == recurrenceType ? _self.recurrenceType : recurrenceType // ignore: cast_nullable_to_non_nullable
as String?,eisenhowerQuadrant: null == eisenhowerQuadrant ? _self.eisenhowerQuadrant : eisenhowerQuadrant // ignore: cast_nullable_to_non_nullable
as String,energyLevel: freezed == energyLevel ? _self.energyLevel : energyLevel // ignore: cast_nullable_to_non_nullable
as String?,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,subtaskCount: null == subtaskCount ? _self.subtaskCount : subtaskCount // ignore: cast_nullable_to_non_nullable
as int,subtaskCompleted: null == subtaskCompleted ? _self.subtaskCompleted : subtaskCompleted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskModel].
extension TaskModelPatterns on TaskModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskModel value)  $default,){
final _that = this;
switch (_that) {
case _TaskModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskModel value)?  $default,){
final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime createdAt,  String notes,  String notesFormat,  DateTime? dueDate,  DateTime? deferDate,  int sortOrder,  bool isCompleted,  DateTime? completedAt,  String? projectId,  String? contextId,  String status,  String? waitingForPerson,  DateTime? waitingForDate,  String? recurrenceRule,  String? recurrenceType,  String eisenhowerQuadrant,  String? energyLevel,  int? estimatedMinutes,  int subtaskCount,  int subtaskCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
return $default(_that.id,_that.title,_that.createdAt,_that.notes,_that.notesFormat,_that.dueDate,_that.deferDate,_that.sortOrder,_that.isCompleted,_that.completedAt,_that.projectId,_that.contextId,_that.status,_that.waitingForPerson,_that.waitingForDate,_that.recurrenceRule,_that.recurrenceType,_that.eisenhowerQuadrant,_that.energyLevel,_that.estimatedMinutes,_that.subtaskCount,_that.subtaskCompleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime createdAt,  String notes,  String notesFormat,  DateTime? dueDate,  DateTime? deferDate,  int sortOrder,  bool isCompleted,  DateTime? completedAt,  String? projectId,  String? contextId,  String status,  String? waitingForPerson,  DateTime? waitingForDate,  String? recurrenceRule,  String? recurrenceType,  String eisenhowerQuadrant,  String? energyLevel,  int? estimatedMinutes,  int subtaskCount,  int subtaskCompleted)  $default,) {final _that = this;
switch (_that) {
case _TaskModel():
return $default(_that.id,_that.title,_that.createdAt,_that.notes,_that.notesFormat,_that.dueDate,_that.deferDate,_that.sortOrder,_that.isCompleted,_that.completedAt,_that.projectId,_that.contextId,_that.status,_that.waitingForPerson,_that.waitingForDate,_that.recurrenceRule,_that.recurrenceType,_that.eisenhowerQuadrant,_that.energyLevel,_that.estimatedMinutes,_that.subtaskCount,_that.subtaskCompleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime createdAt,  String notes,  String notesFormat,  DateTime? dueDate,  DateTime? deferDate,  int sortOrder,  bool isCompleted,  DateTime? completedAt,  String? projectId,  String? contextId,  String status,  String? waitingForPerson,  DateTime? waitingForDate,  String? recurrenceRule,  String? recurrenceType,  String eisenhowerQuadrant,  String? energyLevel,  int? estimatedMinutes,  int subtaskCount,  int subtaskCompleted)?  $default,) {final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
return $default(_that.id,_that.title,_that.createdAt,_that.notes,_that.notesFormat,_that.dueDate,_that.deferDate,_that.sortOrder,_that.isCompleted,_that.completedAt,_that.projectId,_that.contextId,_that.status,_that.waitingForPerson,_that.waitingForDate,_that.recurrenceRule,_that.recurrenceType,_that.eisenhowerQuadrant,_that.energyLevel,_that.estimatedMinutes,_that.subtaskCount,_that.subtaskCompleted);case _:
  return null;

}
}

}

/// @nodoc


class _TaskModel implements TaskModel {
  const _TaskModel({required this.id, required this.title, required this.createdAt, this.notes = '', this.notesFormat = 'markdown', this.dueDate, this.deferDate, this.sortOrder = 0, this.isCompleted = false, this.completedAt, this.projectId, this.contextId, this.status = 'inbox', this.waitingForPerson, this.waitingForDate, this.recurrenceRule, this.recurrenceType, this.eisenhowerQuadrant = 'q2', this.energyLevel, this.estimatedMinutes, this.subtaskCount = 0, this.subtaskCompleted = 0});
  

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
@override@JsonKey() final  String notes;
@override@JsonKey() final  String notesFormat;
@override final  DateTime? dueDate;
@override final  DateTime? deferDate;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isCompleted;
@override final  DateTime? completedAt;
/// Optional FK to parent project.
@override final  String? projectId;
/// Optional FK to GTD context.
@override final  String? contextId;
/// GTD status: inbox, next_action, someday, waiting_for, reference, trash.
@override@JsonKey() final  String status;
/// Person the task is delegated to (for waiting_for status).
@override final  String? waitingForPerson;
/// Date the task was delegated (for waiting_for status).
@override final  DateTime? waitingForDate;
/// RRULE string (RFC 5545) for recurring tasks.
@override final  String? recurrenceRule;
/// Recurrence type: 'fixed' or 'after_completion'.
@override final  String? recurrenceType;
/// Eisenhower quadrant: q1 (Do First), q2 (Schedule), q3 (Delegate),
/// q4 (Drop). Defaults to Q2.
@override@JsonKey() final  String eisenhowerQuadrant;
/// Energy level required: 'high', 'medium', 'low'. Null = unset.
@override final  String? energyLevel;
/// Estimated time in minutes. Null = unset.
@override final  int? estimatedMinutes;
/// Subtask summary (computed, not stored on task row).
@override@JsonKey() final  int subtaskCount;
/// Completed subtask count (computed, not stored on task row).
@override@JsonKey() final  int subtaskCompleted;

/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskModelCopyWith<_TaskModel> get copyWith => __$TaskModelCopyWithImpl<_TaskModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.notesFormat, notesFormat) || other.notesFormat == notesFormat)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.deferDate, deferDate) || other.deferDate == deferDate)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.contextId, contextId) || other.contextId == contextId)&&(identical(other.status, status) || other.status == status)&&(identical(other.waitingForPerson, waitingForPerson) || other.waitingForPerson == waitingForPerson)&&(identical(other.waitingForDate, waitingForDate) || other.waitingForDate == waitingForDate)&&(identical(other.recurrenceRule, recurrenceRule) || other.recurrenceRule == recurrenceRule)&&(identical(other.recurrenceType, recurrenceType) || other.recurrenceType == recurrenceType)&&(identical(other.eisenhowerQuadrant, eisenhowerQuadrant) || other.eisenhowerQuadrant == eisenhowerQuadrant)&&(identical(other.energyLevel, energyLevel) || other.energyLevel == energyLevel)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.subtaskCount, subtaskCount) || other.subtaskCount == subtaskCount)&&(identical(other.subtaskCompleted, subtaskCompleted) || other.subtaskCompleted == subtaskCompleted));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,title,createdAt,notes,notesFormat,dueDate,deferDate,sortOrder,isCompleted,completedAt,projectId,contextId,status,waitingForPerson,waitingForDate,recurrenceRule,recurrenceType,eisenhowerQuadrant,energyLevel,estimatedMinutes,subtaskCount,subtaskCompleted]);

@override
String toString() {
  return 'TaskModel(id: $id, title: $title, createdAt: $createdAt, notes: $notes, notesFormat: $notesFormat, dueDate: $dueDate, deferDate: $deferDate, sortOrder: $sortOrder, isCompleted: $isCompleted, completedAt: $completedAt, projectId: $projectId, contextId: $contextId, status: $status, waitingForPerson: $waitingForPerson, waitingForDate: $waitingForDate, recurrenceRule: $recurrenceRule, recurrenceType: $recurrenceType, eisenhowerQuadrant: $eisenhowerQuadrant, energyLevel: $energyLevel, estimatedMinutes: $estimatedMinutes, subtaskCount: $subtaskCount, subtaskCompleted: $subtaskCompleted)';
}


}

/// @nodoc
abstract mixin class _$TaskModelCopyWith<$Res> implements $TaskModelCopyWith<$Res> {
  factory _$TaskModelCopyWith(_TaskModel value, $Res Function(_TaskModel) _then) = __$TaskModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, String notes, String notesFormat, DateTime? dueDate, DateTime? deferDate, int sortOrder, bool isCompleted, DateTime? completedAt, String? projectId, String? contextId, String status, String? waitingForPerson, DateTime? waitingForDate, String? recurrenceRule, String? recurrenceType, String eisenhowerQuadrant, String? energyLevel, int? estimatedMinutes, int subtaskCount, int subtaskCompleted
});




}
/// @nodoc
class __$TaskModelCopyWithImpl<$Res>
    implements _$TaskModelCopyWith<$Res> {
  __$TaskModelCopyWithImpl(this._self, this._then);

  final _TaskModel _self;
  final $Res Function(_TaskModel) _then;

/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? notes = null,Object? notesFormat = null,Object? dueDate = freezed,Object? deferDate = freezed,Object? sortOrder = null,Object? isCompleted = null,Object? completedAt = freezed,Object? projectId = freezed,Object? contextId = freezed,Object? status = null,Object? waitingForPerson = freezed,Object? waitingForDate = freezed,Object? recurrenceRule = freezed,Object? recurrenceType = freezed,Object? eisenhowerQuadrant = null,Object? energyLevel = freezed,Object? estimatedMinutes = freezed,Object? subtaskCount = null,Object? subtaskCompleted = null,}) {
  return _then(_TaskModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,notesFormat: null == notesFormat ? _self.notesFormat : notesFormat // ignore: cast_nullable_to_non_nullable
as String,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,deferDate: freezed == deferDate ? _self.deferDate : deferDate // ignore: cast_nullable_to_non_nullable
as DateTime?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,waitingForPerson: freezed == waitingForPerson ? _self.waitingForPerson : waitingForPerson // ignore: cast_nullable_to_non_nullable
as String?,waitingForDate: freezed == waitingForDate ? _self.waitingForDate : waitingForDate // ignore: cast_nullable_to_non_nullable
as DateTime?,recurrenceRule: freezed == recurrenceRule ? _self.recurrenceRule : recurrenceRule // ignore: cast_nullable_to_non_nullable
as String?,recurrenceType: freezed == recurrenceType ? _self.recurrenceType : recurrenceType // ignore: cast_nullable_to_non_nullable
as String?,eisenhowerQuadrant: null == eisenhowerQuadrant ? _self.eisenhowerQuadrant : eisenhowerQuadrant // ignore: cast_nullable_to_non_nullable
as String,energyLevel: freezed == energyLevel ? _self.energyLevel : energyLevel // ignore: cast_nullable_to_non_nullable
as String?,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,subtaskCount: null == subtaskCount ? _self.subtaskCount : subtaskCount // ignore: cast_nullable_to_non_nullable
as int,subtaskCompleted: null == subtaskCompleted ? _self.subtaskCompleted : subtaskCompleted // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
