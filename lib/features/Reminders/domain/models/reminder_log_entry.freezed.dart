// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder_log_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReminderLogEntry {

 String get id; ReminderLogKind get kind; DateTime get dueOn; DateTime get at; String? get note;
/// Create a copy of ReminderLogEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderLogEntryCopyWith<ReminderLogEntry> get copyWith => _$ReminderLogEntryCopyWithImpl<ReminderLogEntry>(this as ReminderLogEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReminderLogEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderLogEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.dueOn, _this.dueOn) || other.dueOn == _this.dueOn)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as ReminderLogEntry;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.dueOn,_this.at,_this.note);
}

@override
String toString() {
  final _this = this as ReminderLogEntry;
  return 'ReminderLogEntry(id: ${_this.id}, kind: ${_this.kind}, dueOn: ${_this.dueOn}, at: ${_this.at}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ReminderLogEntryCopyWith<$Res>  {
  factory $ReminderLogEntryCopyWith(ReminderLogEntry value, $Res Function(ReminderLogEntry) _then) = _$ReminderLogEntryCopyWithImpl;
@useResult
$Res call({
 String id, ReminderLogKind kind, DateTime dueOn, DateTime at, String? note
});




}
/// @nodoc
class _$ReminderLogEntryCopyWithImpl<$Res>
    implements $ReminderLogEntryCopyWith<$Res> {
  _$ReminderLogEntryCopyWithImpl(this._self, this._then);

  final ReminderLogEntry _self;
  final $Res Function(ReminderLogEntry) _then;

/// Create a copy of ReminderLogEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? dueOn = null,Object? at = null,Object? note = freezed,}) {
  return _then(ReminderLogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ReminderLogKind,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReminderLogEntry].
extension ReminderLogEntryPatterns on ReminderLogEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReminderLogEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReminderLogEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReminderLogEntry value)  $default,){
final _that = this;
switch (_that) {
case _ReminderLogEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReminderLogEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ReminderLogEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ReminderLogKind kind,  DateTime dueOn,  DateTime at,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReminderLogEntry() when $default != null:
return $default(_that.id,_that.kind,_that.dueOn,_that.at,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ReminderLogKind kind,  DateTime dueOn,  DateTime at,  String? note)  $default,) {final _that = this;
switch (_that) {
case _ReminderLogEntry():
return $default(_that.id,_that.kind,_that.dueOn,_that.at,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ReminderLogKind kind,  DateTime dueOn,  DateTime at,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _ReminderLogEntry() when $default != null:
return $default(_that.id,_that.kind,_that.dueOn,_that.at,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _ReminderLogEntry implements ReminderLogEntry {
  const _ReminderLogEntry({required this.id, required this.kind, required this.dueOn, required this.at, this.note});
  

@override final  String id;
@override final  ReminderLogKind kind;
@override final  DateTime dueOn;
@override final  DateTime at;
@override final  String? note;

/// Create a copy of ReminderLogEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderLogEntryCopyWith<_ReminderLogEntry> get copyWith => __$ReminderLogEntryCopyWithImpl<_ReminderLogEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReminderLogEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn)&&(identical(other.at, at) || other.at == at)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,dueOn,at,note);
}

@override
String toString() {
    return 'ReminderLogEntry(id: $id, kind: $kind, dueOn: $dueOn, at: $at, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ReminderLogEntryCopyWith<$Res> implements $ReminderLogEntryCopyWith<$Res> {
  factory _$ReminderLogEntryCopyWith(_ReminderLogEntry value, $Res Function(_ReminderLogEntry) _then) = __$ReminderLogEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, ReminderLogKind kind, DateTime dueOn, DateTime at, String? note
});




}
/// @nodoc
class __$ReminderLogEntryCopyWithImpl<$Res>
    implements _$ReminderLogEntryCopyWith<$Res> {
  __$ReminderLogEntryCopyWithImpl(this._self, this._then);

  final _ReminderLogEntry _self;
  final $Res Function(_ReminderLogEntry) _then;

/// Create a copy of ReminderLogEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? dueOn = null,Object? at = null,Object? note = freezed,}) {
  return _then(_ReminderLogEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ReminderLogKind,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
