// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_completion_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HabitCompletionModel {

 String get id; String get habitId; DateTime get completedDate; String get type; String get note;
/// Create a copy of HabitCompletionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HabitCompletionModelCopyWith<HabitCompletionModel> get copyWith => _$HabitCompletionModelCopyWithImpl<HabitCompletionModel>(this as HabitCompletionModel, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HabitCompletionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.habitId, habitId) || other.habitId == habitId)&&(identical(other.completedDate, completedDate) || other.completedDate == completedDate)&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,habitId,completedDate,type,note);

@override
String toString() {
  return 'HabitCompletionModel(id: $id, habitId: $habitId, completedDate: $completedDate, type: $type, note: $note)';
}


}

/// @nodoc
abstract mixin class $HabitCompletionModelCopyWith<$Res>  {
  factory $HabitCompletionModelCopyWith(HabitCompletionModel value, $Res Function(HabitCompletionModel) _then) = _$HabitCompletionModelCopyWithImpl;
@useResult
$Res call({
 String id, String habitId, DateTime completedDate, String type, String note
});




}
/// @nodoc
class _$HabitCompletionModelCopyWithImpl<$Res>
    implements $HabitCompletionModelCopyWith<$Res> {
  _$HabitCompletionModelCopyWithImpl(this._self, this._then);

  final HabitCompletionModel _self;
  final $Res Function(HabitCompletionModel) _then;

/// Create a copy of HabitCompletionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? habitId = null,Object? completedDate = null,Object? type = null,Object? note = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,habitId: null == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as String,completedDate: null == completedDate ? _self.completedDate : completedDate // ignore: cast_nullable_to_non_nullable
as DateTime,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [HabitCompletionModel].
extension HabitCompletionModelPatterns on HabitCompletionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HabitCompletionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HabitCompletionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HabitCompletionModel value)  $default,){
final _that = this;
switch (_that) {
case _HabitCompletionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HabitCompletionModel value)?  $default,){
final _that = this;
switch (_that) {
case _HabitCompletionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String habitId,  DateTime completedDate,  String type,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HabitCompletionModel() when $default != null:
return $default(_that.id,_that.habitId,_that.completedDate,_that.type,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String habitId,  DateTime completedDate,  String type,  String note)  $default,) {final _that = this;
switch (_that) {
case _HabitCompletionModel():
return $default(_that.id,_that.habitId,_that.completedDate,_that.type,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String habitId,  DateTime completedDate,  String type,  String note)?  $default,) {final _that = this;
switch (_that) {
case _HabitCompletionModel() when $default != null:
return $default(_that.id,_that.habitId,_that.completedDate,_that.type,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _HabitCompletionModel extends HabitCompletionModel {
  const _HabitCompletionModel({required this.id, required this.habitId, required this.completedDate, this.type = 'completed', this.note = ''}): super._();
  

@override final  String id;
@override final  String habitId;
@override final  DateTime completedDate;
@override@JsonKey() final  String type;
@override@JsonKey() final  String note;

/// Create a copy of HabitCompletionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HabitCompletionModelCopyWith<_HabitCompletionModel> get copyWith => __$HabitCompletionModelCopyWithImpl<_HabitCompletionModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HabitCompletionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.habitId, habitId) || other.habitId == habitId)&&(identical(other.completedDate, completedDate) || other.completedDate == completedDate)&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,habitId,completedDate,type,note);

@override
String toString() {
  return 'HabitCompletionModel(id: $id, habitId: $habitId, completedDate: $completedDate, type: $type, note: $note)';
}


}

/// @nodoc
abstract mixin class _$HabitCompletionModelCopyWith<$Res> implements $HabitCompletionModelCopyWith<$Res> {
  factory _$HabitCompletionModelCopyWith(_HabitCompletionModel value, $Res Function(_HabitCompletionModel) _then) = __$HabitCompletionModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String habitId, DateTime completedDate, String type, String note
});




}
/// @nodoc
class __$HabitCompletionModelCopyWithImpl<$Res>
    implements _$HabitCompletionModelCopyWith<$Res> {
  __$HabitCompletionModelCopyWithImpl(this._self, this._then);

  final _HabitCompletionModel _self;
  final $Res Function(_HabitCompletionModel) _then;

/// Create a copy of HabitCompletionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? habitId = null,Object? completedDate = null,Object? type = null,Object? note = null,}) {
  return _then(_HabitCompletionModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,habitId: null == habitId ? _self.habitId : habitId // ignore: cast_nullable_to_non_nullable
as String,completedDate: null == completedDate ? _self.completedDate : completedDate // ignore: cast_nullable_to_non_nullable
as DateTime,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
