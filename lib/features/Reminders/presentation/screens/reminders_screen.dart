import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/domain/models/reminder.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_tile.dart';
import 'package:dvir/features/Reminders/presentation/components/reminders_section.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_app_bar.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_divider.dart';
import 'package:dvir/features/Shared/presentation/dv_empty_view.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_button.dart';
import 'package:dvir/features/Shared/presentation/dv_page_head.dart';
import 'package:dvir/features/Shared/presentation/dv_scaffold.dart';
import 'package:dvir/features/Shared/presentation/dv_section_title.dart';
import 'package:dvir/features/Shared/presentation/dv_tiles_skeleton.dart';
import 'package:dvir/features/Units/application/unit_controller.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every date one object keeps, for when the hub shows only the nearest.
///
/// The one place a closed one-off or a paused one is still seen: the hub
/// keeps to what is ahead, and "when was the meter last checked" is answered
/// here.
class UnitRemindersScreen extends ConsumerWidget {
  const UnitRemindersScreen({required this.unitId, super.key});

  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unitId = this.unitId;
    final scope = ScopeRef.unit(unitId);
    final canEdit = ref.watch(isUnitKeeperProvider(unitId));
    final reminders = ref.watch(remindersProvider(scope));

    ref.listen(
      reminderActionsProvider(scope),
      (previous, next) => next.showFailure(context, ref),
    );

    return DvScaffold(
      appBar: DvAppBar(
        title: '',
        actions: [
          if (canEdit)
            DvIconButton(
              onPressed: () => RemindersSection.add(context, ref, unitId),
              icon: AppIcons.add,
              tooltip: l10n.unitAddCta,
            ),
        ],
      ),
      body: Column(
        children: [
          DvPageHead(
            l10n.reminders,
            count: reminders.value?.where(RemindersSection.isOpen).length,
            of: ref.watch(unitProvider(unitId)).value?.label,
          ),
          Expanded(
            child: DvAsyncView<List<Reminder>>(
              value: reminders,
              skeleton: const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: DvTilesSkeleton(),
              ),
              onRetry: () => ref.invalidate(remindersProvider(scope)),
              builder: (context, reminders) => reminders.isEmpty
                  ? DvEmptyView.page(
                      message: l10n.remindersEmpty,
                      icon: AppIcons.date,
                    )
                  : _Dates(
                      scope: scope,
                      reminders: reminders,
                      canEdit: canEdit,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dates extends StatelessWidget {
  const _Dates({
    required this.scope,
    required this.reminders,
    required this.canEdit,
  });

  final ScopeRef scope;
  final List<Reminder> reminders;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = this.scope;
    final canEdit = this.canEdit;
    final open = reminders.where(RemindersSection.isOpen).toList();
    final paused = reminders
        .where((one) => one.doneAt == null && one.pausedAt != null)
        .toList();
    // Most recently done first: the question asked of this group is "when
    // did we last", and the answer is the top row.
    final done = reminders.where((reminder) => reminder.doneAt != null).toList()
      ..sort((one, other) => _doneAt(other).compareTo(_doneAt(one)));

    Widget tile(Reminder reminder) =>
        ReminderTile(scope: scope, reminder: reminder, canEdit: canEdit);

    // A group that opens the page needs no gap above it.
    List<Widget> group(
      String title,
      List<Reminder> members, {
      required bool first,
    }) => [
      if (!first) const SizedBox(height: AppSpacing.xl),
      DvSectionTitle(title, count: members.length),
      for (final (index, reminder) in members.indexed) ...[
        if (index > 0) const DvDivider(),
        tile(reminder),
      ],
    ];

    return ListView(
      padding: context.pagePadding,
      children: [
        for (final (index, reminder) in open.indexed) ...[
          if (index > 0) const DvDivider(),
          tile(reminder),
        ],
        if (paused.isNotEmpty)
          ...group(l10n.reminderPaused, paused, first: open.isEmpty),
        if (done.isNotEmpty)
          ...group(
            l10n.remindersDone,
            done,
            first: open.isEmpty && paused.isEmpty,
          ),
      ],
    );
  }

  static DateTime _doneAt(Reminder reminder) =>
      reminder.doneAt ?? reminder.dueOn;
}
