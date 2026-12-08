import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/core/extensions/date_time_x.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/models/reminder_log_entry.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_log_kind.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_note_sheet.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_divider.dart';
import 'package:dvir/features/Shared/presentation/dv_empty_view.dart';
import 'package:dvir/features/Shared/presentation/dv_sheet.dart';
import 'package:dvir/features/Shared/presentation/dv_tiles_skeleton.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every time a reminder was done or skipped, latest first, each with room
/// for a note — the answer to "when was the boiler last serviced, and by
/// whom".
///
/// Titled with the reminder itself: the sheet opens from one row, and
/// «Історія» alone would not say whose.
class ReminderHistorySheet extends ConsumerWidget {
  const ReminderHistorySheet({
    required this.scope,
    required this.reminder,
    super.key,
  });

  final ScopeRef scope;
  final Reminder reminder;

  static Future<void> open(
    BuildContext context, {
    required ScopeRef scope,
    required Reminder reminder,
  }) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    routeSettings: const RouteSettings(name: 'ReminderHistorySheet'),
    builder: (context) =>
        ReminderHistorySheet(scope: scope, reminder: reminder),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scope = this.scope;
    final reminder = this.reminder;
    final log = ref.watch(reminderLogProvider(reminder.id));

    // Keeps the actions alive while a note is saved. Their failures are told
    // by the list this sheet was opened from, which listens already; a second
    // `showFailure` here would raise every toast twice.
    ref.listen(reminderActionsProvider(scope), (_, _) {});

    return DvSheet(
      title: reminder.title,
      child: DvAsyncView<List<ReminderLogEntry>>(
        value: log,
        skeleton: const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: DvTilesSkeleton(),
        ),
        onRetry: () => ref.invalidate(reminderLogProvider(reminder.id)),
        builder: (context, lines) {
          if (lines.isEmpty) {
            return DvEmptyView(message: l10n.reminderHistoryEmpty);
          }

          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              for (final (index, line) in lines.indexed) ...[
                if (index > 0) const DvDivider(),
                _Line(scope: scope, reminderId: reminder.id, line: line),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// One press: what it was and when, and its note — or the offer of one.
class _Line extends ConsumerWidget {
  const _Line({
    required this.scope,
    required this.reminderId,
    required this.line,
  });

  final ScopeRef scope;
  final String reminderId;
  final ReminderLogEntry line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scope = this.scope;
    final reminderId = this.reminderId;
    final line = this.line;
    final note = line.note;
    final scheme = context.colorScheme;

    Future<void> editNote() async {
      final actions = ref.read(reminderActionsProvider(scope).notifier);

      final written = await ReminderNoteSheet.open(context, note: note);
      if (written == null) return;

      await actions.setNote(line, reminderId, written);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: editNote,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          spacing: AppSpacing.md,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(switch (line.kind) {
                    ReminderLogKind.done => l10n.reminderComplete,
                    ReminderLogKind.skipped => l10n.reminderLogSkipped,
                  }, style: context.textTheme.bodyLarge),
                  Text(
                    note ?? l10n.reminderNoteAdd,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: note == null
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            // The day of the press, not the date it closed: "when was it
            // last done" is asked of the first.
            Text(
              line.at.toLocal().asShortDate,
              style: context.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
