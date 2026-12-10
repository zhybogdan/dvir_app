// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_notifications.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `main_unit.dart` overrides it with the plugin.

@ProviderFor(reminderNotifications)
final reminderNotificationsProvider = ReminderNotificationsProvider._();

/// `main_unit.dart` overrides it with the plugin.

final class ReminderNotificationsProvider
    extends
        $FunctionalProvider<
          ReminderNotifications,
          ReminderNotifications,
          ReminderNotifications
        >
    with $Provider<ReminderNotifications> {
  /// `main_unit.dart` overrides it with the plugin.
  ReminderNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderNotificationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderNotificationsHash();

  @$internal
  @override
  $ProviderElement<ReminderNotifications> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReminderNotifications create(Ref ref) {
    return reminderNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderNotifications value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderNotifications>(value),
    );
  }
}

String _$reminderNotificationsHash() =>
    r'4514ff9944b9b213a40f1cd750ea55341d7d204c';
