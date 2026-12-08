// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminders_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The dates one scope keeps, nearest first, done ones included.
///
/// Kept alive like the other lists of the hub, and for the same reason: a
/// section scrolled out of view loses its last listener. Every action below
/// invalidates it.

@ProviderFor(reminders)
final remindersProvider = RemindersFamily._();

/// The dates one scope keeps, nearest first, done ones included.
///
/// Kept alive like the other lists of the hub, and for the same reason: a
/// section scrolled out of view loses its last listener. Every action below
/// invalidates it.

final class RemindersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Reminder>>,
          List<Reminder>,
          FutureOr<List<Reminder>>
        >
    with $FutureModifier<List<Reminder>>, $FutureProvider<List<Reminder>> {
  /// The dates one scope keeps, nearest first, done ones included.
  ///
  /// Kept alive like the other lists of the hub, and for the same reason: a
  /// section scrolled out of view loses its last listener. Every action below
  /// invalidates it.
  RemindersProvider._({
    required RemindersFamily super.from,
    required ScopeRef super.argument,
  }) : super(
         retry: null,
         name: r'remindersProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$remindersHash();

  @override
  String toString() {
    return r'remindersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Reminder>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Reminder>> create(Ref ref) {
    final argument = this.argument as ScopeRef;
    return reminders(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RemindersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$remindersHash() => r'ec8e9d5de44d1f7ce945440f10372dd29a21212d';

/// The dates one scope keeps, nearest first, done ones included.
///
/// Kept alive like the other lists of the hub, and for the same reason: a
/// section scrolled out of view loses its last listener. Every action below
/// invalidates it.

final class RemindersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Reminder>>, ScopeRef> {
  RemindersFamily._()
    : super(
        retry: null,
        name: r'remindersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The dates one scope keeps, nearest first, done ones included.
  ///
  /// Kept alive like the other lists of the hub, and for the same reason: a
  /// section scrolled out of view loses its last listener. Every action below
  /// invalidates it.

  RemindersProvider call(ScopeRef scope) =>
      RemindersProvider._(argument: scope, from: this);

  @override
  String toString() => r'remindersProvider';
}

/// Adding, editing, completing, putting off and dropping the reminders of one
/// scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.

@ProviderFor(ReminderActions)
final reminderActionsProvider = ReminderActionsFamily._();

/// Adding, editing, completing, putting off and dropping the reminders of one
/// scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.
final class ReminderActionsProvider
    extends $AsyncNotifierProvider<ReminderActions, void> {
  /// Adding, editing, completing, putting off and dropping the reminders of one
  /// scope.
  ///
  /// **A screen driving this must also listen to it**, as with
  /// `ContactActions`: nothing watches it for a value, so without a listener it
  /// is disposed the moment it is read, and its failures reach nobody.
  ReminderActionsProvider._({
    required ReminderActionsFamily super.from,
    required ScopeRef super.argument,
  }) : super(
         retry: null,
         name: r'reminderActionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reminderActionsHash();

  @override
  String toString() {
    return r'reminderActionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ReminderActions create() => ReminderActions();

  @override
  bool operator ==(Object other) {
    return other is ReminderActionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reminderActionsHash() => r'df75e023cabd9c760b5d00bad121b573a3a80631';

/// Adding, editing, completing, putting off and dropping the reminders of one
/// scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.

final class ReminderActionsFamily extends $Family
    with
        $ClassFamilyOverride<
          ReminderActions,
          AsyncValue<void>,
          void,
          FutureOr<void>,
          ScopeRef
        > {
  ReminderActionsFamily._()
    : super(
        retry: null,
        name: r'reminderActionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Adding, editing, completing, putting off and dropping the reminders of one
  /// scope.
  ///
  /// **A screen driving this must also listen to it**, as with
  /// `ContactActions`: nothing watches it for a value, so without a listener it
  /// is disposed the moment it is read, and its failures reach nobody.

  ReminderActionsProvider call(ScopeRef scope) =>
      ReminderActionsProvider._(argument: scope, from: this);

  @override
  String toString() => r'reminderActionsProvider';
}

/// Adding, editing, completing, putting off and dropping the reminders of one
/// scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.

abstract class _$ReminderActions extends $AsyncNotifier<void> {
  late final _$args = ref.$arg as ScopeRef;
  ScopeRef get scope => _$args;

  FutureOr<void> build(ScopeRef scope);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
