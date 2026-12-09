// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Reminder {

 String get id; String get title; DateTime get dueOn; int get leadDays; int? get repeatMonths; String? get documentId; DateTime? get doneAt; DateTime? get pausedAt; DateTime? get lastDoneAt; String? get documentTitle;
/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderCopyWith<Reminder> get copyWith => _$ReminderCopyWithImpl<Reminder>(this as Reminder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Reminder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Reminder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.dueOn, _this.dueOn) || other.dueOn == _this.dueOn)&&(identical(other.leadDays, _this.leadDays) || other.leadDays == _this.leadDays)&&(identical(other.repeatMonths, _this.repeatMonths) || other.repeatMonths == _this.repeatMonths)&&(identical(other.documentId, _this.documentId) || other.documentId == _this.documentId)&&(identical(other.doneAt, _this.doneAt) || other.doneAt == _this.doneAt)&&(identical(other.pausedAt, _this.pausedAt) || other.pausedAt == _this.pausedAt)&&(identical(other.lastDoneAt, _this.lastDoneAt) || other.lastDoneAt == _this.lastDoneAt)&&(identical(other.documentTitle, _this.documentTitle) || other.documentTitle == _this.documentTitle));
}


@override
int get hashCode {
  final _this = this as Reminder;
  return Object.hash(runtimeType,_this.id,_this.title,_this.dueOn,_this.leadDays,_this.repeatMonths,_this.documentId,_this.doneAt,_this.pausedAt,_this.lastDoneAt,_this.documentTitle);
}

@override
String toString() {
  final _this = this as Reminder;
  return 'Reminder(id: ${_this.id}, title: ${_this.title}, dueOn: ${_this.dueOn}, leadDays: ${_this.leadDays}, repeatMonths: ${_this.repeatMonths}, documentId: ${_this.documentId}, doneAt: ${_this.doneAt}, pausedAt: ${_this.pausedAt}, lastDoneAt: ${_this.lastDoneAt}, documentTitle: ${_this.documentTitle})';
}


}

/// @nodoc
abstract mixin class $ReminderCopyWith<$Res>  {
  factory $ReminderCopyWith(Reminder value, $Res Function(Reminder) _then) = _$ReminderCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime dueOn, int leadDays, int? repeatMonths, String? documentId, DateTime? doneAt, DateTime? pausedAt, DateTime? lastDoneAt, String? documentTitle
});




}
/// @nodoc
class _$ReminderCopyWithImpl<$Res>
    implements $ReminderCopyWith<$Res> {
  _$ReminderCopyWithImpl(this._self, this._then);

  final Reminder _self;
  final $Res Function(Reminder) _then;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? dueOn = null,Object? leadDays = null,Object? repeatMonths = freezed,Object? documentId = freezed,Object? doneAt = freezed,Object? pausedAt = freezed,Object? lastDoneAt = freezed,Object? documentTitle = freezed,}) {
  return _then(Reminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,leadDays: null == leadDays ? _self.leadDays : leadDays // ignore: cast_nullable_to_non_nullable
as int,repeatMonths: freezed == repeatMonths ? _self.repeatMonths : repeatMonths // ignore: cast_nullable_to_non_nullable
as int?,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String?,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastDoneAt: freezed == lastDoneAt ? _self.lastDoneAt : lastDoneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,documentTitle: freezed == documentTitle ? _self.documentTitle : documentTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Reminder].
extension ReminderPatterns on Reminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Reminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Reminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Reminder value)  $default,){
final _that = this;
switch (_that) {
case _Reminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Reminder value)?  $default,){
final _that = this;
switch (_that) {
case _Reminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DateTime dueOn,  int leadDays,  int? repeatMonths,  String? documentId,  DateTime? doneAt,  DateTime? pausedAt,  DateTime? lastDoneAt,  String? documentTitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Reminder() when $default != null:
return $default(_that.id,_that.title,_that.dueOn,_that.leadDays,_that.repeatMonths,_that.documentId,_that.doneAt,_that.pausedAt,_that.lastDoneAt,_that.documentTitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DateTime dueOn,  int leadDays,  int? repeatMonths,  String? documentId,  DateTime? doneAt,  DateTime? pausedAt,  DateTime? lastDoneAt,  String? documentTitle)  $default,) {final _that = this;
switch (_that) {
case _Reminder():
return $default(_that.id,_that.title,_that.dueOn,_that.leadDays,_that.repeatMonths,_that.documentId,_that.doneAt,_that.pausedAt,_that.lastDoneAt,_that.documentTitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DateTime dueOn,  int leadDays,  int? repeatMonths,  String? documentId,  DateTime? doneAt,  DateTime? pausedAt,  DateTime? lastDoneAt,  String? documentTitle)?  $default,) {final _that = this;
switch (_that) {
case _Reminder() when $default != null:
return $default(_that.id,_that.title,_that.dueOn,_that.leadDays,_that.repeatMonths,_that.documentId,_that.doneAt,_that.pausedAt,_that.lastDoneAt,_that.documentTitle);case _:
  return null;

}
}

}

/// @nodoc


class _Reminder implements Reminder {
  const _Reminder({required this.id, required this.title, required this.dueOn, this.leadDays = Reminder.defaultLeadDays, this.repeatMonths, this.documentId, this.doneAt, this.pausedAt, this.lastDoneAt, this.documentTitle});
  

@override final  String id;
@override final  String title;
@override final  DateTime dueOn;
@override@JsonKey() final  int leadDays;
@override final  int? repeatMonths;
@override final  String? documentId;
@override final  DateTime? doneAt;
@override final  DateTime? pausedAt;
@override final  DateTime? lastDoneAt;
@override final  String? documentTitle;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderCopyWith<_Reminder> get copyWith => __$ReminderCopyWithImpl<_Reminder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Reminder&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn)&&(identical(other.leadDays, leadDays) || other.leadDays == leadDays)&&(identical(other.repeatMonths, repeatMonths) || other.repeatMonths == repeatMonths)&&(identical(other.documentId, documentId) || other.documentId == documentId)&&(identical(other.doneAt, doneAt) || other.doneAt == doneAt)&&(identical(other.pausedAt, pausedAt) || other.pausedAt == pausedAt)&&(identical(other.lastDoneAt, lastDoneAt) || other.lastDoneAt == lastDoneAt)&&(identical(other.documentTitle, documentTitle) || other.documentTitle == documentTitle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,dueOn,leadDays,repeatMonths,documentId,doneAt,pausedAt,lastDoneAt,documentTitle);
}

@override
String toString() {
    return 'Reminder(id: $id, title: $title, dueOn: $dueOn, leadDays: $leadDays, repeatMonths: $repeatMonths, documentId: $documentId, doneAt: $doneAt, pausedAt: $pausedAt, lastDoneAt: $lastDoneAt, documentTitle: $documentTitle)';
}


}

/// @nodoc
abstract mixin class _$ReminderCopyWith<$Res> implements $ReminderCopyWith<$Res> {
  factory _$ReminderCopyWith(_Reminder value, $Res Function(_Reminder) _then) = __$ReminderCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime dueOn, int leadDays, int? repeatMonths, String? documentId, DateTime? doneAt, DateTime? pausedAt, DateTime? lastDoneAt, String? documentTitle
});




}
/// @nodoc
class __$ReminderCopyWithImpl<$Res>
    implements _$ReminderCopyWith<$Res> {
  __$ReminderCopyWithImpl(this._self, this._then);

  final _Reminder _self;
  final $Res Function(_Reminder) _then;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? dueOn = null,Object? leadDays = null,Object? repeatMonths = freezed,Object? documentId = freezed,Object? doneAt = freezed,Object? pausedAt = freezed,Object? lastDoneAt = freezed,Object? documentTitle = freezed,}) {
  return _then(_Reminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,leadDays: null == leadDays ? _self.leadDays : leadDays // ignore: cast_nullable_to_non_nullable
as int,repeatMonths: freezed == repeatMonths ? _self.repeatMonths : repeatMonths // ignore: cast_nullable_to_non_nullable
as int?,documentId: freezed == documentId ? _self.documentId : documentId // ignore: cast_nullable_to_non_nullable
as String?,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastDoneAt: freezed == lastDoneAt ? _self.lastDoneAt : lastDoneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,documentTitle: freezed == documentTitle ? _self.documentTitle : documentTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
