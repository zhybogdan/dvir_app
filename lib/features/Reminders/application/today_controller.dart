import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'today_controller.g.dart';

/// The calendar day the phone is in — local midnight of it — for everything
/// that says how far a date is.
///
/// A provider rather than `DateTime.now()` at build, because nothing rebuilds
/// a list at midnight: an app left open overnight kept saying «Через 1 день»
/// about today. It moves on at midnight, and on coming back to the app, which
/// is how most nights pass — the screen goes off, not the app.
@Riverpod(keepAlive: true)
class Today extends _$Today {
  @override
  DateTime build() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    final midnight = Timer(tomorrow.difference(now), ref.invalidateSelf);
    final lifecycle = AppLifecycleListener(onResume: _onResume);
    ref.onDispose(() {
      midnight.cancel();
      lifecycle.dispose();
    });

    return today;
  }

  // Only a new day rebuilds what watches this; coming back the same day
  // changes nothing.
  void _onResume() {
    final now = DateTime.now();
    if (DateTime(now.year, now.month, now.day) != state) ref.invalidateSelf();
  }
}
