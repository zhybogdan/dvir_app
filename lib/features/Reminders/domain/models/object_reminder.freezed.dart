// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'object_reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ObjectReminder {

 ScopeRef get scope; String get objectLabel; Reminder get reminder; String? get parentLabel;
/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ObjectReminderCopyWith<ObjectReminder> get copyWith => _$ObjectReminderCopyWithImpl<ObjectReminder>(this as ObjectReminder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ObjectReminder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ObjectReminder&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.objectLabel, _this.objectLabel) || other.objectLabel == _this.objectLabel)&&(identical(other.reminder, _this.reminder) || other.reminder == _this.reminder)&&(identical(other.parentLabel, _this.parentLabel) || other.parentLabel == _this.parentLabel));
}


@override
int get hashCode {
  final _this = this as ObjectReminder;
  return Object.hash(runtimeType,_this.scope,_this.objectLabel,_this.reminder,_this.parentLabel);
}

@override
String toString() {
  final _this = this as ObjectReminder;
  return 'ObjectReminder(scope: ${_this.scope}, objectLabel: ${_this.objectLabel}, reminder: ${_this.reminder}, parentLabel: ${_this.parentLabel})';
}


}

/// @nodoc
abstract mixin class $ObjectReminderCopyWith<$Res>  {
  factory $ObjectReminderCopyWith(ObjectReminder value, $Res Function(ObjectReminder) _then) = _$ObjectReminderCopyWithImpl;
@useResult
$Res call({
 ScopeRef scope, String objectLabel, Reminder reminder, String? parentLabel
});


$ScopeRefCopyWith<$Res> get scope;$ReminderCopyWith<$Res> get reminder;

}
/// @nodoc
class _$ObjectReminderCopyWithImpl<$Res>
    implements $ObjectReminderCopyWith<$Res> {
  _$ObjectReminderCopyWithImpl(this._self, this._then);

  final ObjectReminder _self;
  final $Res Function(ObjectReminder) _then;

/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scope = null,Object? objectLabel = null,Object? reminder = null,Object? parentLabel = freezed,}) {
  return _then(ObjectReminder(
scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ScopeRef,objectLabel: null == objectLabel ? _self.objectLabel : objectLabel // ignore: cast_nullable_to_non_nullable
as String,reminder: null == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as Reminder,parentLabel: freezed == parentLabel ? _self.parentLabel : parentLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScopeRefCopyWith<$Res> get scope {
  
  return $ScopeRefCopyWith<$Res>(_self.scope, (value) {
    return _then(_self.copyWith(scope: value));
  });
}/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReminderCopyWith<$Res> get reminder {
  
  return $ReminderCopyWith<$Res>(_self.reminder, (value) {
    return _then(_self.copyWith(reminder: value));
  });
}
}


/// Adds pattern-matching-related methods to [ObjectReminder].
extension ObjectReminderPatterns on ObjectReminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ObjectReminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ObjectReminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ObjectReminder value)  $default,){
final _that = this;
switch (_that) {
case _ObjectReminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ObjectReminder value)?  $default,){
final _that = this;
switch (_that) {
case _ObjectReminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScopeRef scope,  String objectLabel,  Reminder reminder,  String? parentLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ObjectReminder() when $default != null:
return $default(_that.scope,_that.objectLabel,_that.reminder,_that.parentLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScopeRef scope,  String objectLabel,  Reminder reminder,  String? parentLabel)  $default,) {final _that = this;
switch (_that) {
case _ObjectReminder():
return $default(_that.scope,_that.objectLabel,_that.reminder,_that.parentLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScopeRef scope,  String objectLabel,  Reminder reminder,  String? parentLabel)?  $default,) {final _that = this;
switch (_that) {
case _ObjectReminder() when $default != null:
return $default(_that.scope,_that.objectLabel,_that.reminder,_that.parentLabel);case _:
  return null;

}
}

}

/// @nodoc


class _ObjectReminder implements ObjectReminder {
  const _ObjectReminder({required this.scope, required this.objectLabel, required this.reminder, this.parentLabel});
  

@override final  ScopeRef scope;
@override final  String objectLabel;
@override final  Reminder reminder;
@override final  String? parentLabel;

/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ObjectReminderCopyWith<_ObjectReminder> get copyWith => __$ObjectReminderCopyWithImpl<_ObjectReminder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ObjectReminder&&(identical(other.scope, scope) || other.scope == scope)&&(identical(other.objectLabel, objectLabel) || other.objectLabel == objectLabel)&&(identical(other.reminder, reminder) || other.reminder == reminder)&&(identical(other.parentLabel, parentLabel) || other.parentLabel == parentLabel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,scope,objectLabel,reminder,parentLabel);
}

@override
String toString() {
    return 'ObjectReminder(scope: $scope, objectLabel: $objectLabel, reminder: $reminder, parentLabel: $parentLabel)';
}


}

/// @nodoc
abstract mixin class _$ObjectReminderCopyWith<$Res> implements $ObjectReminderCopyWith<$Res> {
  factory _$ObjectReminderCopyWith(_ObjectReminder value, $Res Function(_ObjectReminder) _then) = __$ObjectReminderCopyWithImpl;
@override @useResult
$Res call({
 ScopeRef scope, String objectLabel, Reminder reminder, String? parentLabel
});


@override $ScopeRefCopyWith<$Res> get scope;@override $ReminderCopyWith<$Res> get reminder;

}
/// @nodoc
class __$ObjectReminderCopyWithImpl<$Res>
    implements _$ObjectReminderCopyWith<$Res> {
  __$ObjectReminderCopyWithImpl(this._self, this._then);

  final _ObjectReminder _self;
  final $Res Function(_ObjectReminder) _then;

/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scope = null,Object? objectLabel = null,Object? reminder = null,Object? parentLabel = freezed,}) {
  return _then(_ObjectReminder(
scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ScopeRef,objectLabel: null == objectLabel ? _self.objectLabel : objectLabel // ignore: cast_nullable_to_non_nullable
as String,reminder: null == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as Reminder,parentLabel: freezed == parentLabel ? _self.parentLabel : parentLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScopeRefCopyWith<$Res> get scope {
  
  return $ScopeRefCopyWith<$Res>(_self.scope, (value) {
    return _then(_self.copyWith(scope: value));
  });
}/// Create a copy of ObjectReminder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReminderCopyWith<$Res> get reminder {
  
  return $ReminderCopyWith<$Res>(_self.reminder, (value) {
    return _then(_self.copyWith(reminder: value));
  });
}
}

// dart format on
