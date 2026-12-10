import 'package:dvir/app/icons.dart';
import 'package:dvir/app/routes.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/core/extensions/date_time_x.dart';
import 'package:dvir/core/extensions/widget_ref_x.dart';
import 'package:dvir/core/notifications/toast_controller.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_sheet.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_tile.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_card_list.dart';
import 'package:dvir/features/Shared/presentation/dv_empty_view.dart';
import 'package:dvir/features/Shared/presentation/dv_section_title.dart';
import 'package:dvir/features/Shared/presentation/dv_text_button.dart';
import 'package:dvir/features/Shared/presentation/dv_tiles_skeleton.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How many dates the hub shows before sending the reader to the object's own
/// list — the same five as every other section of it.
const int remindersPreview = 5;

/// The dates kept against an object, as one section of its hub.
///
/// Only what is still ahead: a one-off marked done and a paused one have
/// nothing to say here, and stay on the object's own list.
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

  /// «Нагадати про термін» on a document: the sheet starts from its name, and
  /// the reminder keeps a link to it.
  ///
  /// Nothing on a papers screen listens to the reminder actions, so they are
  /// held for the length of it; and the list the reminder went to is not on
  /// screen, so a toast says where it went.
  static Future<void> addFromDocument(
    BuildContext context,
    WidgetRef ref, {
    required ScopeRef scope,
    required String documentId,
    required String title,
  }) {
    final l10n = AppLocalizations.of(context);
    final provider = reminderActionsProvider(scope);
    final toasts = ref.read(toastControllerProvider.notifier);

    return ref.holding(context, provider, () async {
      // Read once the hold is in place, and before the first await.
      final actions = ref.read(provider.notifier);
      final draft = await ReminderSheet.open(context, title: title);
      if (draft == null) return;

      final added = await actions.add(
        title: draft.title,
        dueOn: draft.dueOn,
        repeatMonths: draft.repeatMonths,
        leadDays: draft.leadDays,
        documentId: documentId,
      );
      if (added) toasts.success(l10n.reminderSetOn(draft.dueOn.asShortDate));
    });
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
          count: reminders.value?.where(isOpen).length,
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
            final open = reminders.where(isOpen).toList();
            final hiddenCount = reminders.length - open.length;
            void openList() =>
                context.push(AppRoutes.unitRemindersPath(unitId));

            // The way out says what is behind it. Past five, it is the rest of
            // what is ahead; otherwise, only closed and paused ones are kept
            // out of sight, and without a link they could not be reached.
            final way = open.length > remindersPreview
                ? l10n.remindersShowAll(open.length)
                : hiddenCount > 0
                ? l10n.remindersAllLink(reminders.length)
                : null;

            final wayButton = way == null
                ? null
                : DvTextButton(
                    label: way,
                    icon: AppIcons.expand,
                    onPressed: openList,
                  );

            // With nothing ahead, the empty state is the card and the way to
            // the closed ones stays under it: a card holding only a link would
            // read as a list of one.
            if (open.isEmpty) {
              return Column(
                children: [
                  DvEmptyView(message: l10n.remindersEmpty),
                  ?wayButton,
                ],
              );
            }

            // Overdue ones come first without sorting here: the list is read
            // nearest date first, and a passed date is the nearest of all.
            return DvCardList(
              footer: wayButton,
              children: [
                for (final reminder in open.take(remindersPreview))
                  ReminderTile(
                    scope: scope,
                    reminder: reminder,
                    canEdit: canEdit,
                    padding: const EdgeInsets.all(AppSpacing.md),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// Still ahead — neither a one-off marked done nor a paused one.
  static bool isOpen(Reminder reminder) =>
      reminder.doneAt == null && reminder.pausedAt == null;
}
