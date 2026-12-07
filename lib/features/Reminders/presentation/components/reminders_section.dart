import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_sheet.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_tile.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_empty_view.dart';
import 'package:dvir/features/Shared/presentation/dv_section_title.dart';
import 'package:dvir/features/Shared/presentation/dv_tiles_skeleton.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The dates kept against an object, as one section of its hub.
///
/// Only what is still ahead: a one-off marked done has nothing left to say
/// here, and stays on the object's own list.
class RemindersSection extends ConsumerWidget {
  const RemindersSection({required this.unitId, super.key});

  final String unitId;

  /// Opens the sheet and files what comes back. Static for the reason
  /// `ContactsSection.add` is: the object's own list offers the same first
  /// step.
  static Future<void> add(
    BuildContext context,
    WidgetRef ref,
    String unitId,
  ) async {
    final actions = ref.read(
      reminderActionsProvider(ScopeRef.unit(unitId)).notifier,
    );

    final draft = await ReminderSheet.open(context);
    if (draft == null) return;

    await actions.add(
      title: draft.title,
      dueOn: draft.dueOn,
      repeatMonths: draft.repeatMonths,
      leadDays: draft.leadDays,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unitId = this.unitId;
    final scope = ScopeRef.unit(unitId);
    final canEdit = ref.watch(isUnitKeeperProvider(unitId));

    // The actions are fired from callbacks and watched by nobody, so this
    // subscription is what keeps them alive long enough to answer.
    ref.listen(
      reminderActionsProvider(scope),
      (previous, next) => next.showFailure(context, ref),
    );

    final reminders = ref.watch(remindersProvider(scope));

    return Column(
      children: [
        DvSectionTitle(
          l10n.reminders,
          count: reminders.value?.where(_isOpen).length,
          action: canEdit
              ? (
                  label: l10n.unitAddCta,
                  onPressed: () => add(context, ref, unitId),
                )
              : null,
        ),
        DvAsyncView<List<Reminder>>(
          value: reminders,
          skeleton: const DvTilesSkeleton(),
          onRetry: () => ref.invalidate(remindersProvider(scope)),
          builder: (context, reminders) {
            final open = reminders.where(_isOpen).toList();
            if (open.isEmpty) {
              return DvEmptyView(message: l10n.remindersEmpty);
            }

            // Overdue ones come first without sorting here: the list is read
            // nearest date first, and a passed date is the nearest of all.
            return Column(
              children: [
                for (final reminder in open)
                  ReminderTile(
                    scope: scope,
                    reminder: reminder,
                    canEdit: canEdit,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  static bool _isOpen(Reminder reminder) => reminder.doneAt == null;
}
