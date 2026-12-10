// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_tap_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether a tap on a reminder notification is still waiting to open «Скоро».
///
/// A flag to clear rather than an event: a tap that started the app arrives
/// while the splash is still up, and has to be there once the home screen,
/// which answers it, is.
///
/// The home screen is what reads this first, so the flag can only rise after
/// its listener is in place, and no answer is ever missed.

@ProviderFor(NoticeTap)
final noticeTapProvider = NoticeTapProvider._();

/// Whether a tap on a reminder notification is still waiting to open «Скоро».
///
/// A flag to clear rather than an event: a tap that started the app arrives
/// while the splash is still up, and has to be there once the home screen,
/// which answers it, is.
///
/// The home screen is what reads this first, so the flag can only rise after
/// its listener is in place, and no answer is ever missed.
final class NoticeTapProvider extends $NotifierProvider<NoticeTap, bool> {
  /// Whether a tap on a reminder notification is still waiting to open «Скоро».
  ///
  /// A flag to clear rather than an event: a tap that started the app arrives
  /// while the splash is still up, and has to be there once the home screen,
  /// which answers it, is.
  ///
  /// The home screen is what reads this first, so the flag can only rise after
  /// its listener is in place, and no answer is ever missed.
  NoticeTapProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeTapProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeTapHash();

  @$internal
  @override
  NoticeTap create() => NoticeTap();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$noticeTapHash() => r'31b3ace3532cd2907446b63facf79843d7c3c154';

/// Whether a tap on a reminder notification is still waiting to open «Скоро».
///
/// A flag to clear rather than an event: a tap that started the app arrives
/// while the splash is still up, and has to be there once the home screen,
/// which answers it, is.
///
/// The home screen is what reads this first, so the flag can only rise after
/// its listener is in place, and no answer is ever missed.

abstract class _$NoticeTap extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
