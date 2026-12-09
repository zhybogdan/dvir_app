import 'package:dvir/core/error/failure_l10n.dart';
import 'package:dvir/core/notifications/toast_controller.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';

extension WidgetRefX on WidgetRef {
  /// Runs [body] with [actions] kept alive and their failures toasted, for a
  /// screen that drives actions it does not otherwise listen to.
  ///
  /// An actions notifier nobody listens to is disposed the moment it is read,
  /// and whatever it was doing — saving a reminder from a paper, opening a
  /// paper from a reminder — is dropped without a word. A screen that owns
  /// the actions listens in `build`; one that borrows them for a moment does
  /// it here. Everything [body] needs from the ref is read before it awaits,
  /// as anywhere else.
  Future<T> holding<T>(
    BuildContext context,
    ProviderListenable<AsyncValue<void>> actions,
    Future<T> Function() body,
  ) async {
    final l10n = AppLocalizations.of(context);
    final toasts = read(toastControllerProvider.notifier);
    final subscription = listenManual(actions, (previous, next) {
      if (next case AsyncError(:final error)) {
        toasts.error(errorMessage(error, l10n));
      }
    });

    try {
      return await body();
    } finally {
      subscription.close();
    }
  }
}
