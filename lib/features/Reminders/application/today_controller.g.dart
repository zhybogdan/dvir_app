// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The calendar day the phone is in — local midnight of it — for everything
/// that says how far a date is.
///
/// A provider rather than `DateTime.now()` at build, because nothing rebuilds
/// a list at midnight: an app left open overnight kept saying «Через 1 день»
/// about today. It moves on at midnight, and on coming back to the app, which
/// is how most nights pass — the screen goes off, not the app.

@ProviderFor(Today)
final todayProvider = TodayProvider._();

/// The calendar day the phone is in — local midnight of it — for everything
/// that says how far a date is.
///
/// A provider rather than `DateTime.now()` at build, because nothing rebuilds
/// a list at midnight: an app left open overnight kept saying «Через 1 день»
/// about today. It moves on at midnight, and on coming back to the app, which
/// is how most nights pass — the screen goes off, not the app.
final class TodayProvider extends $NotifierProvider<Today, DateTime> {
  /// The calendar day the phone is in — local midnight of it — for everything
  /// that says how far a date is.
  ///
  /// A provider rather than `DateTime.now()` at build, because nothing rebuilds
  /// a list at midnight: an app left open overnight kept saying «Через 1 день»
  /// about today. It moves on at midnight, and on coming back to the app, which
  /// is how most nights pass — the screen goes off, not the app.
  TodayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayHash();

  @$internal
  @override
  Today create() => Today();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$todayHash() => r'ea7426d055bcd38422264eebb1817f117762fc91';

/// The calendar day the phone is in — local midnight of it — for everything
/// that says how far a date is.
///
/// A provider rather than `DateTime.now()` at build, because nothing rebuilds
/// a list at midnight: an app left open overnight kept saying «Через 1 день»
/// about today. It moves on at midnight, and on coming back to the app, which
/// is how most nights pass — the screen goes off, not the app.

abstract class _$Today extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
