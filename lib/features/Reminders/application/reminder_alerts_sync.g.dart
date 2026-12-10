// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_alerts_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps the phone's notifications in step with the open reminders.
///
/// It rebuilds from the list rather than being told about each change: every
/// action on a reminder, a deleted document or object, and a restored backup
/// already invalidate `openReminders`, so one listener covers all of them, and
/// a change added later cannot forget to call it. The language is watched too,
/// since the wording was fixed when the notifications were set.
///
/// Mounted by the app for the whole session. A failure is left to the
/// provider observer to log: the screens show every date by themselves, and a
/// notification that could not be set is nothing the person can act on.

@ProviderFor(reminderAlertsSync)
final reminderAlertsSyncProvider = ReminderAlertsSyncProvider._();

/// Keeps the phone's notifications in step with the open reminders.
///
/// It rebuilds from the list rather than being told about each change: every
/// action on a reminder, a deleted document or object, and a restored backup
/// already invalidate `openReminders`, so one listener covers all of them, and
/// a change added later cannot forget to call it. The language is watched too,
/// since the wording was fixed when the notifications were set.
///
/// Mounted by the app for the whole session. A failure is left to the
/// provider observer to log: the screens show every date by themselves, and a
/// notification that could not be set is nothing the person can act on.

final class ReminderAlertsSyncProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Keeps the phone's notifications in step with the open reminders.
  ///
  /// It rebuilds from the list rather than being told about each change: every
  /// action on a reminder, a deleted document or object, and a restored backup
  /// already invalidate `openReminders`, so one listener covers all of them, and
  /// a change added later cannot forget to call it. The language is watched too,
  /// since the wording was fixed when the notifications were set.
  ///
  /// Mounted by the app for the whole session. A failure is left to the
  /// provider observer to log: the screens show every date by themselves, and a
  /// notification that could not be set is nothing the person can act on.
  ReminderAlertsSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderAlertsSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderAlertsSyncHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return reminderAlertsSync(ref);
  }
}

String _$reminderAlertsSyncHash() =>
    r'6465b249d96fa4ec7ff7a6f4d8759d711876fa99';
