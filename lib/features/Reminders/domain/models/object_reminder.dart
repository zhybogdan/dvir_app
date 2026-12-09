import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'object_reminder.freezed.dart';

/// A reminder read with the object it belongs to, for a list that crosses
/// objects.
///
/// Beside [Reminder] rather than a scope id inside it: every list of one
/// object already knows its scope, and only this one needs the object's name.
///
/// [parentLabel] is set on an object inside another: two houses each with a
/// «Котельня» would otherwise read alike.
@freezed
abstract class ObjectReminder with _$ObjectReminder {
  const factory ObjectReminder({
    required ScopeRef scope,
    required String objectLabel,
    required Reminder reminder,
    String? parentLabel,
  }) = _ObjectReminder;
}
