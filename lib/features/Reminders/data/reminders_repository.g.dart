// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminders_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Defaults to throwing, and `main_unit.dart` overrides it.
///
/// The connected build has no `reminders` table in Postgres yet (see the
/// roadmap's deferred list), so there is no implementation to default to, and
/// a screen reaching for one should fail loudly rather than show an empty list.

@ProviderFor(remindersRepository)
final remindersRepositoryProvider = RemindersRepositoryProvider._();

/// Defaults to throwing, and `main_unit.dart` overrides it.
///
/// The connected build has no `reminders` table in Postgres yet (see the
/// roadmap's deferred list), so there is no implementation to default to, and
/// a screen reaching for one should fail loudly rather than show an empty list.

final class RemindersRepositoryProvider
    extends
        $FunctionalProvider<
          RemindersRepository,
          RemindersRepository,
          RemindersRepository
        >
    with $Provider<RemindersRepository> {
  /// Defaults to throwing, and `main_unit.dart` overrides it.
  ///
  /// The connected build has no `reminders` table in Postgres yet (see the
  /// roadmap's deferred list), so there is no implementation to default to, and
  /// a screen reaching for one should fail loudly rather than show an empty list.
  RemindersRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remindersRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remindersRepositoryHash();

  @$internal
  @override
  $ProviderElement<RemindersRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RemindersRepository create(Ref ref) {
    return remindersRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemindersRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemindersRepository>(value),
    );
  }
}

String _$remindersRepositoryHash() =>
    r'6e3681cdc052af15096763fdabb3ef8a29848ecc';
