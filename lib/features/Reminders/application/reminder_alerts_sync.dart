import 'package:dvir/core/config/app_locales.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/data/reminder_notifications.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_alerts.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_alert_kind.dart';
import 'package:dvir/features/Settings/application/locale_controller.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_alerts_sync.g.dart';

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
@Riverpod(keepAlive: true)
Future<void> reminderAlertsSync(Ref ref) async {
  final notifications = ref.watch(reminderNotificationsProvider);
  final l10n = lookupAppLocalizations(
    ref.watch(localeControllerProvider) ??
        basicLocaleListResolution(
          WidgetsBinding.instance.platformDispatcher.locales,
          AppLocales.supported,
        ),
  );
  final reminders = await ref.watch(openRemindersProvider.future);

  final alerts = ReminderAlerts.plan(reminders, DateTime.now());

  await notifications.replaceAll([
    for (final alert in alerts)
      ReminderNotice(
        id: alert.id,
        at: alert.at,
        title: alert.reminder.reminder.title,
        body: l10n.reminderNoticeBody(switch (alert.kind) {
          ReminderAlertKind.soon => l10n.reminderInDays(
            alert.reminder.reminder.leadDays,
          ),
          ReminderAlertKind.due => l10n.reminderToday,
        }, _objectOf(alert.reminder)),
      ),
  ], channelName: l10n.reminders);
}

// As «Скоро» names it, so the notification and the row it leads to agree.
String _objectOf(ObjectReminder one) => switch (one.parentLabel) {
  final parent? => '$parent › ${one.objectLabel}',
  null => one.objectLabel,
};
