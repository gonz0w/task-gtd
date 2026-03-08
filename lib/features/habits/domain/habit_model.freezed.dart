// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitModel {

 String get id; String get title; DateTime get createdAt; String get emoji; String get frequency; int get weeklyTarget; int get graceDays; int get maxSkipsPerWeek; String get timeOfDay; String? get linkedTaskId; int get sortOrder; bool get isArchived;
/// Create a copy of HabitModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitModelCopyWith<HabitModel> get copyWith => _$HabitModelCopyWithImpl<HabitModel>(this as HabitModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.weeklyTarget, weeklyTarget) || other.weeklyTarget == weeklyTarget)&&(identical(other.graceDays, graceDays) || other.graceDays == graceDays)&&(identical(other.maxSkipsPerWeek, maxSkipsPerWeek) || other.maxSkipsPerWeek == maxSkipsPerWeek)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay)&&(identical(other.linkedTaskId, linkedTaskId) || other.linkedTaskId == linkedTaskId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,emoji,frequency,weeklyTarget,graceDays,maxSkipsPerWeek,timeOfDay,linkedTaskId,sortOrder,isArchived);

@override
String toString() {
  return 'HabitModel(id: $id, title: $title, createdAt: $createdAt, emoji: $emoji, frequency: $frequency, weeklyTarget: $weeklyTarget, graceDays: $graceDays, maxSkipsPerWeek: $maxSkipsPerWeek, timeOfDay: $timeOfDay, linkedTaskId: $linkedTaskId, sortOrder: $sortOrder, isArchived: $isArchived)';
}


}

/// @nodoc
abstract mixin class $HabitModelCopyWith<$Res>  {
  factory $HabitModelCopyWith(HabitModel value, $Res Function(HabitModel) _then) = _$HabitModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime createdAt, String emoji, String frequency, int weeklyTarget, int graceDays, int maxSkipsPerWeek, String timeOfDay, String? linkedTaskId, int sortOrder, bool isArchived
});




}
/// @nodoc
class _$HabitModelCopyWithImpl<$Res>
    implements $HabitModelCopyWith<$Res> {
  _$HabitModelCopyWithImpl(this._self, this._then);

  final HabitModel _self;
  final $Res Function(HabitModel) _then;

/// Create a copy of HabitModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? emoji = null,Object? frequency = null,Object? weeklyTarget = null,Object? graceDays = null,Object? maxSkipsPerWeek = null,Object? timeOfDay = null,Object? linkedTaskId = freezed,Object? sortOrder = null,Object? isArchived = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String,weeklyTarget: null == weeklyTarget ? _self.weeklyTarget : weeklyTarget // ignore: cast_nullable_to_non_nullable
as int,graceDays: null == graceDays ? _self.graceDays : graceDays // ignore: cast_nullable_to_non_nullable
as int,maxSkipsPerWeek: null == maxSkipsPerWeek ? _self.maxSkipsPerWeek : maxSkipsPerWeek // ignore: cast_nullable_to_non_nullable
as int,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,linkedTaskId: freezed == linkedTaskId ? _self.linkedTaskId : linkedTaskId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HabitModel].
extension HabitModelPatterns on HabitModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitModel value)  $default,){
final _that = this;
switch (_that) {
case _HabitModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitModel value)?  $default,){
final _that = this;
switch (_that) {
case _HabitModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime createdAt,  String emoji,  String frequency,  int weeklyTarget,  int graceDays,  int maxSkipsPerWeek,  String timeOfDay,  String? linkedTaskId,  int sortOrder,  bool isArchived)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitModel() when $default != null:
return $default(_that.id,_that.title,_that.createdAt,_that.emoji,_that.frequency,_that.weeklyTarget,_that.graceDays,_that.maxSkipsPerWeek,_that.timeOfDay,_that.linkedTaskId,_that.sortOrder,_that.isArchived);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime createdAt,  String emoji,  String frequency,  int weeklyTarget,  int graceDays,  int maxSkipsPerWeek,  String timeOfDay,  String? linkedTaskId,  int sortOrder,  bool isArchived)  $default,) {final _that = this;
switch (_that) {
case _HabitModel():
return $default(_that.id,_that.title,_that.createdAt,_that.emoji,_that.frequency,_that.weeklyTarget,_that.graceDays,_that.maxSkipsPerWeek,_that.timeOfDay,_that.linkedTaskId,_that.sortOrder,_that.isArchived);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime createdAt,  String emoji,  String frequency,  int weeklyTarget,  int graceDays,  int maxSkipsPerWeek,  String timeOfDay,  String? linkedTaskId,  int sortOrder,  bool isArchived)?  $default,) {final _that = this;
switch (_that) {
case _HabitModel() when $default != null:
return $default(_that.id,_that.title,_that.createdAt,_that.emoji,_that.frequency,_that.weeklyTarget,_that.graceDays,_that.maxSkipsPerWeek,_that.timeOfDay,_that.linkedTaskId,_that.sortOrder,_that.isArchived);case _:
  return null;

}
}

}

/// @nodoc


class _HabitModel extends HabitModel {
  const _HabitModel({required this.id, required this.title, required this.createdAt, this.emoji = '', this.frequency = 'daily', this.weeklyTarget = 1, this.graceDays = 1, this.maxSkipsPerWeek = 1, this.timeOfDay = 'anytime', this.linkedTaskId, this.sortOrder = 0, this.isArchived = false}): super._();
  

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
@override@JsonKey() final  String emoji;
@override@JsonKey() final  String frequency;
@override@JsonKey() final  int weeklyTarget;
@override@JsonKey() final  int graceDays;
@override@JsonKey() final  int maxSkipsPerWeek;
@override@JsonKey() final  String timeOfDay;
@override final  String? linkedTaskId;
@override@JsonKey() final  int sortOrder;
@override@JsonKey() final  bool isArchived;

/// Create a copy of HabitModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitModelCopyWith<_HabitModel> get copyWith => __$HabitModelCopyWithImpl<_HabitModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.weeklyTarget, weeklyTarget) || other.weeklyTarget == weeklyTarget)&&(identical(other.graceDays, graceDays) || other.graceDays == graceDays)&&(identical(other.maxSkipsPerWeek, maxSkipsPerWeek) || other.maxSkipsPerWeek == maxSkipsPerWeek)&&(identical(other.timeOfDay, timeOfDay) || other.timeOfDay == timeOfDay)&&(identical(other.linkedTaskId, linkedTaskId) || other.linkedTaskId == linkedTaskId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,emoji,frequency,weeklyTarget,graceDays,maxSkipsPerWeek,timeOfDay,linkedTaskId,sortOrder,isArchived);

@override
String toString() {
  return 'HabitModel(id: $id, title: $title, createdAt: $createdAt, emoji: $emoji, frequency: $frequency, weeklyTarget: $weeklyTarget, graceDays: $graceDays, maxSkipsPerWeek: $maxSkipsPerWeek, timeOfDay: $timeOfDay, linkedTaskId: $linkedTaskId, sortOrder: $sortOrder, isArchived: $isArchived)';
}


}

/// @nodoc
abstract mixin class _$HabitModelCopyWith<$Res> implements $HabitModelCopyWith<$Res> {
  factory _$HabitModelCopyWith(_HabitModel value, $Res Function(_HabitModel) _then) = __$HabitModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, String emoji, String frequency, int weeklyTarget, int graceDays, int maxSkipsPerWeek, String timeOfDay, String? linkedTaskId, int sortOrder, bool isArchived
});




}
/// @nodoc
class __$HabitModelCopyWithImpl<$Res>
    implements _$HabitModelCopyWith<$Res> {
  __$HabitModelCopyWithImpl(this._self, this._then);

  final _HabitModel _self;
  final $Res Function(_HabitModel) _then;

/// Create a copy of HabitModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? emoji = null,Object? frequency = null,Object? weeklyTarget = null,Object? graceDays = null,Object? maxSkipsPerWeek = null,Object? timeOfDay = null,Object? linkedTaskId = freezed,Object? sortOrder = null,Object? isArchived = null,}) {
  return _then(_HabitModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String,weeklyTarget: null == weeklyTarget ? _self.weeklyTarget : weeklyTarget // ignore: cast_nullable_to_non_nullable
as int,graceDays: null == graceDays ? _self.graceDays : graceDays // ignore: cast_nullable_to_non_nullable
as int,maxSkipsPerWeek: null == maxSkipsPerWeek ? _self.maxSkipsPerWeek : maxSkipsPerWeek // ignore: cast_nullable_to_non_nullable
as int,timeOfDay: null == timeOfDay ? _self.timeOfDay : timeOfDay // ignore: cast_nullable_to_non_nullable
as String,linkedTaskId: freezed == linkedTaskId ? _self.linkedTaskId : linkedTaskId // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
