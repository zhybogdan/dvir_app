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

/// What is ahead in every object at once, for «Скоро» and the line on the
/// home screen.
///
/// Kept alive because the home screen will watch it the whole session. Every
/// [ReminderActions], whatever its scope, invalidates it along with its own
/// list.

@ProviderFor(openReminders)
final openRemindersProvider = OpenRemindersProvider._();

/// What is ahead in every object at once, for «Скоро» and the line on the
/// home screen.
///
/// Kept alive because the home screen will watch it the whole session. Every
/// [ReminderActions], whatever its scope, invalidates it along with its own
/// list.

final class OpenRemindersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ObjectReminder>>,
          List<ObjectReminder>,
          FutureOr<List<ObjectReminder>>
        >
    with
        $FutureModifier<List<ObjectReminder>>,
        $FutureProvider<List<ObjectReminder>> {
  /// What is ahead in every object at once, for «Скоро» and the line on the
  /// home screen.
  ///
  /// Kept alive because the home screen will watch it the whole session. Every
  /// [ReminderActions], whatever its scope, invalidates it along with its own
  /// list.
  OpenRemindersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openRemindersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openRemindersHash();

  @$internal
  @override
  $FutureProviderElement<List<ObjectReminder>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ObjectReminder>> create(Ref ref) {
    return openReminders(ref);
  }
}

String _$openRemindersHash() => r'cd7c3a75be4dedb350ac822089c8b81dee8f6ecf';

/// What the line on «Мої об'єкти» says, or null while there is nothing to
/// say.
///
/// Null too while the list loads or when it failed: the line is a nudge, not
/// the list itself, and «Скоро» is where a failure is shown. It is also how
/// the connected build, which has no reminders at all, draws no line.

@ProviderFor(dueSummary)
final dueSummaryProvider = DueSummaryProvider._();

/// What the line on «Мої об'єкти» says, or null while there is nothing to
/// say.
///
/// Null too while the list loads or when it failed: the line is a nudge, not
/// the list itself, and «Скоро» is where a failure is shown. It is also how
/// the connected build, which has no reminders at all, draws no line.

final class DueSummaryProvider
    extends $FunctionalProvider<DueSummary?, DueSummary?, DueSummary?>
    with $Provider<DueSummary?> {
  /// What the line on «Мої об'єкти» says, or null while there is nothing to
  /// say.
  ///
  /// Null too while the list loads or when it failed: the line is a nudge, not
  /// the list itself, and «Скоро» is where a failure is shown. It is also how
  /// the connected build, which has no reminders at all, draws no line.
  DueSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dueSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dueSummaryHash();

  @$internal
  @override
  $ProviderElement<DueSummary?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DueSummary? create(Ref ref) {
    return dueSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DueSummary? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DueSummary?>(value),
    );
  }
}

String _$dueSummaryHash() => r'a82eed5c8627c4adbb359b7f924e24e23fbe7ef1';

/// One reminder's history, latest first — read when its sheet opens and let
/// go when it closes.

@ProviderFor(reminderLog)
final reminderLogProvider = ReminderLogFamily._();

/// One reminder's history, latest first — read when its sheet opens and let
/// go when it closes.

final class ReminderLogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ReminderLogEntry>>,
          List<ReminderLogEntry>,
          FutureOr<List<ReminderLogEntry>>
        >
    with
        $FutureModifier<List<ReminderLogEntry>>,
        $FutureProvider<List<ReminderLogEntry>> {
  /// One reminder's history, latest first — read when its sheet opens and let
  /// go when it closes.
  ReminderLogProvider._({
    required ReminderLogFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'reminderLogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reminderLogHash();

  @override
  String toString() {
    return r'reminderLogProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ReminderLogEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ReminderLogEntry>> create(Ref ref) {
    final argument = this.argument as String;
    return reminderLog(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReminderLogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reminderLogHash() => r'451eaed32346fa90799c38595623add70c1b3e38';

/// One reminder's history, latest first — read when its sheet opens and let
/// go when it closes.

final class ReminderLogFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ReminderLogEntry>>, String> {
  ReminderLogFamily._()
    : super(
        retry: null,
        name: r'reminderLogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One reminder's history, latest first — read when its sheet opens and let
  /// go when it closes.

  ReminderLogProvider call(String reminderId) =>
      ReminderLogProvider._(argument: reminderId, from: this);

  @override
  String toString() => r'reminderLogProvider';
}

/// Adding, editing, completing, putting off, pausing and dropping the
/// reminders of one scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.

@ProviderFor(ReminderActions)
final reminderActionsProvider = ReminderActionsFamily._();

/// Adding, editing, completing, putting off, pausing and dropping the
/// reminders of one scope.
///
/// **A screen driving this must also listen to it**, as with
/// `ContactActions`: nothing watches it for a value, so without a listener it
/// is disposed the moment it is read, and its failures reach nobody.
final class ReminderActionsProvider
    extends $AsyncNotifierProvider<ReminderActions, void> {
  /// Adding, editing, completing, putting off, pausing and dropping the
  /// reminders of one scope.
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

String _$reminderActionsHash() => r'0d1922e2e25c0743f7971c55bf0e80c2a767e95c';

/// Adding, editing, completing, putting off, pausing and dropping the
/// reminders of one scope.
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

  /// Adding, editing, completing, putting off, pausing and dropping the
  /// reminders of one scope.
  ///
  /// **A screen driving this must also listen to it**, as with
  /// `ContactActions`: nothing watches it for a value, so without a listener it
  /// is disposed the moment it is read, and its failures reach nobody.

  ReminderActionsProvider call(ScopeRef scope) =>
      ReminderActionsProvider._(argument: scope, from: this);

  @override
  String toString() => r'reminderActionsProvider';
}

/// Adding, editing, completing, putting off, pausing and dropping the
/// reminders of one scope.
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
