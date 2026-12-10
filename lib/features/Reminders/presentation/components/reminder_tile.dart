import 'package:dvir/app/icons.dart';
import 'package:dvir/app/routes.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/core/extensions/date_time_x.dart';
import 'package:dvir/core/extensions/widget_ref_x.dart';
import 'package:dvir/core/notifications/toast_controller.dart';
import 'package:dvir/features/Documents/application/documents_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/application/today_controller.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_status.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_history_sheet.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_sheet.dart';
import 'package:dvir/features/Reminders/presentation/reminder_l10n.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_confirm_dialog.dart';
import 'package:dvir/features/Shared/presentation/dv_date_field.dart';
import 'package:dvir/features/Shared/presentation/dv_menu.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One reminder as a line of a list: what, when, and how far away.
///
/// Shared by the hub's section, the object's own list and «Скоро»,
/// so the three cannot drift into different rows for the same date.
///
/// No card of its own, as with the phones: on an object it is one line of the
/// section's card, on the full lists one line of the page. Tapping the line
/// opens its menu for whoever keeps the list — unlike a phone, a reminder has
/// no one obvious thing to do when touched, and «Виконано» is the one that is
/// done most.
class ReminderTile extends ConsumerWidget {
  const ReminderTile({
    required this.scope,
    required this.reminder,
    required this.canEdit,
    this.objectLabel,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    super.key,
  });

  final ScopeRef scope;
  final Reminder reminder;

  /// Whether the person looking keeps this scope's list.
  final bool canEdit;

  /// Set on a list that crosses objects: the row then says whose date it is,
  /// and its menu leads to that object.
  final String? objectLabel;

  /// Inside the line, so the ink of a tap covers all of it. A line on the page
  /// takes the page's gutter; a line in a card needs the card's own.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scope = this.scope;
    final reminder = this.reminder;
    final objectLabel = this.objectLabel;
    final padding = this.padding;
    final scheme = context.colorScheme;
    final repeat = reminder.repeatMonths;
    final lastDoneAt = reminder.lastDoneAt;
    // Set from a paper, a reminder starts with the paper's name; left as it
    // is, the line would only say the title again. The menu still opens it.
    final documentTitle = switch (reminder.documentTitle) {
      final title? when !_sameName(title, reminder.title) => title,
      _ => null,
    };
    final when = [
      ?objectLabel,
      reminder.dueOn.asShortDate,
      if (repeat != null) reminderRepeatLabel(repeat, l10n),
    ].join(' · ');

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: canEdit
          ? () => DvMenu.show(
              context,
              items: _actionsFor(
                context,
                ref,
                scope: scope,
                reminder: reminder,
                leadsToObject: objectLabel != null,
              ),
            )
          : null,
      child: Padding(
        padding: padding,
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyLarge,
                  ),
                  Text(
                    when,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  // Not on a closed one-off, whose distance already says
                  // when it was done.
                  if (lastDoneAt != null && reminder.doneAt == null)
                    Text(
                      l10n.reminderLastDone(lastDoneAt.toLocal().asShortDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (documentTitle != null)
                    Row(
                      spacing: AppSpacing.xs,
                      children: [
                        Icon(
                          AppIcons.documentGeneric,
                          size: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                        Flexible(
                          child: Text(
                            documentTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            _Distance(reminder: reminder),
          ],
        ),
      ),
    );
  }

  static List<DvMenuItem> _actionsFor(
    BuildContext context,
    WidgetRef ref, {
    required ScopeRef scope,
    required Reminder reminder,
    required bool leadsToObject,
  }) {
    final l10n = AppLocalizations.of(context);

    // Held before the sheet and the dialog: after an await the ref may no
    // longer be the one this row was built with.
    final actions = ref.read(reminderActionsProvider(scope).notifier);
    final toasts = ref.read(toastControllerProvider.notifier);

    // A repeating one does not leave the list, it changes its date — and a
    // row that only changes its date looks as if the tap did nothing. Every
    // press that moves or closes a date can be taken back from its toast.
    void announce(Reminder? saved, {required VoidCallback undo}) {
      if (saved == null) return;

      toasts.success(
        saved.doneAt != null
            ? l10n.reminderComplete
            : l10n.reminderNextOn(saved.dueOn.asShortDate),
        actionLabel: l10n.reminderUndo,
        onAction: undo,
      );
    }

    Future<void> complete() async => announce(
      await actions.complete(reminder),
      undo: () => actions.undo(reminder.id),
    );

    Future<void> skip() async => announce(
      await actions.skip(reminder),
      undo: () => actions.undo(reminder.id),
    );

    // Undone by writing the reminder back as it was: a move leaves no line in
    // the history to take back.
    void moved(Reminder? saved) {
      if (saved == null) return;

      toasts.success(
        l10n.reminderMovedTo(saved.dueOn.asShortDate),
        actionLabel: l10n.reminderUndo,
        onAction: () => actions.edit(reminder),
      );
    }

    Future<void> pickDay() async {
      final today = DateTime.now();
      final picked = await DvDateField.pick(
        context,
        initialDate: reminder.dueOn,
        firstDate: DateTime(today.year, today.month, today.day),
        lastDate: DateTime(today.year + ReminderSheet.yearsAhead),
      );
      if (picked == null) return;

      moved(await actions.moveTo(reminder, picked));
    }

    // A repeating one whose date went by while paused comes back at a new
    // one, and the row should say so rather than quietly change it.
    Future<void> resume() async {
      final saved = await actions.resume(reminder);
      if (saved == null || saved.dueOn == reminder.dueOn) return;

      toasts.success(l10n.reminderNextOn(saved.dueOn.asShortDate));
    }

    // A menu of its own rather than three more rows in this one: the row
    // menu is long already, and the three are one answer to one question.
    Future<void> postpone() => DvMenu.show(
      context,
      items: [
        DvMenuItem(
          label: l10n.reminderPostponeWeek,
          icon: AppIcons.postpone,
          onSelected: () async =>
              moved(await actions.postpone(reminder, days: 7)),
        ),
        DvMenuItem(
          label: l10n.reminderPostponeMonth,
          icon: AppIcons.postpone,
          onSelected: () async =>
              moved(await actions.postpone(reminder, months: 1)),
        ),
        DvMenuItem(
          label: l10n.reminderPostponePick,
          icon: AppIcons.date,
          onSelected: pickDay,
        ),
      ],
    );

    Future<void> edit() async {
      final draft = await ReminderSheet.open(context, reminder: reminder);
      if (draft == null) return;

      await actions.edit(
        reminder.copyWith(
          title: draft.title,
          dueOn: draft.dueOn,
          repeatMonths: draft.repeatMonths,
          leadDays: draft.leadDays,
        ),
      );
    }

    Future<void> remove() async {
      final confirmed = await DvConfirmDialog.ask(
        context,
        title: l10n.deleteReminderTitle,
        message: l10n.deleteReminderBody(reminder.title),
        confirmLabel: l10n.deleteReminder,
        icon: AppIcons.delete,
      );
      if (!confirmed) return;

      await actions.remove(reminder.id);
    }

    // A closed one-off is a record of when. A new date would not reopen it;
    // «Повернути» does, by taking the close back. A paused one is neither
    // done nor put off: the one thing to do with it is to take it back up.
    final isClosed = reminder.doneAt != null;
    final isPaused = reminder.pausedAt != null;
    final repeats = (reminder.repeatMonths ?? 0) > 0;
    final editItem = DvMenuItem(
      label: l10n.editReminder,
      icon: AppIcons.edit,
      onSelected: edit,
    );

    return [
      if (isClosed)
        DvMenuItem(
          label: l10n.reminderReopen,
          icon: AppIcons.undo,
          onSelected: () => actions.undo(reminder.id),
        )
      else if (isPaused) ...[
        DvMenuItem(
          label: l10n.reminderResume,
          icon: AppIcons.resume,
          onSelected: resume,
        ),
        editItem,
      ] else ...[
        DvMenuItem(
          label: l10n.reminderComplete,
          icon: AppIcons.done,
          onSelected: complete,
        ),
        if (repeats)
          DvMenuItem(
            label: l10n.reminderSkip,
            icon: AppIcons.skip,
            onSelected: skip,
          ),
        DvMenuItem(
          label: l10n.reminderPostpone,
          icon: AppIcons.postpone,
          onSelected: postpone,
        ),
        editItem,
        DvMenuItem(
          label: l10n.reminderPause,
          icon: AppIcons.pause,
          onSelected: () => actions.pause(reminder),
        ),
      ],
      DvMenuItem(
        label: l10n.reminderHistory,
        icon: AppIcons.history,
        onSelected: () => ReminderHistorySheet.open(
          context,
          scope: scope,
          reminder: reminder,
        ),
      ),
      if (reminder.documentId case final documentId?)
        DvMenuItem(
          label: l10n.reminderOpenDocument,
          icon: AppIcons.documentGeneric,
          onSelected: () => _openDocument(context, ref, scope, documentId),
        ),
      if (scope case UnitScope(:final id) when leadsToObject)
        DvMenuItem(
          label: l10n.reminderOpenObject,
          icon: AppIcons.forward,
          onSelected: () => context.push(AppRoutes.unitPath(id)),
        ),
      DvMenuItem(
        label: l10n.deleteReminder,
        icon: AppIcons.delete,
        onSelected: remove,
        isDestructive: true,
      ),
    ];
  }

  static bool _sameName(String one, String other) =>
      one.trim().toLowerCase() == other.trim().toLowerCase();

  /// Opens the paper a reminder was set from, as its own row would.
  ///
  /// The row knows only the paper's id, so the paper is found in its
  /// object's list — the same scope, since a reminder is set on the object
  /// that holds the paper. The papers' actions are borrowed: nothing on a
  /// list of dates listens to them.
  static Future<void> _openDocument(
    BuildContext context,
    WidgetRef ref,
    ScopeRef scope,
    String documentId,
  ) {
    final provider = documentActionsProvider(scope);

    return ref.holding(context, provider, () async {
      final actions = ref.read(provider.notifier);
      final documents = await ref.read(documentsProvider(scope).future);
      final document = documents.where((one) => one.id == documentId);
      if (document.isEmpty) return;

      await actions.open(document.first);
    });
  }
}

/// How far the day is, in words — and nothing at all once it is further than
/// the lead: the date under the title already says it, and "через 300 днів"
/// is a number nobody reads. A closed one says when it was closed.
class _Distance extends ConsumerWidget {
  const _Distance({required this.reminder});

  final Reminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = context.colorScheme;
    final now = ref.watch(todayProvider);
    final daysLeft = reminder.daysLeftOn(now);

    final (text, color) = switch (reminder.statusOn(now)) {
      ReminderStatus.overdue => (
        l10n.reminderOverdueDays(-daysLeft),
        scheme.error,
      ),
      ReminderStatus.soon when daysLeft == 0 => (
        l10n.reminderToday,
        scheme.primary,
      ),
      ReminderStatus.soon => (l10n.reminderInDays(daysLeft), scheme.primary),
      ReminderStatus.done => (
        l10n.reminderDoneOn((reminder.doneAt ?? now).toLocal().asShortDate),
        scheme.onSurfaceVariant,
      ),
      ReminderStatus.paused => (l10n.reminderPaused, scheme.onSurfaceVariant),
      ReminderStatus.later => (null, null),
    };
    if (text == null) return const SizedBox.shrink();

    return Text(
      text,
      style: context.textTheme.labelMedium?.copyWith(color: color),
    );
  }
}
