import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/application/today_controller.dart';
import 'package:dvir/features/Reminders/domain/models/object_reminder.dart';
import 'package:dvir/features/Reminders/domain/reminder_schedule.dart';
import 'package:dvir/features/Reminders/domain/types/reminder_status.dart';
import 'package:dvir/features/Reminders/presentation/components/reminder_tile.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_app_bar.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_divider.dart';
import 'package:dvir/features/Shared/presentation/dv_empty_view.dart';
import 'package:dvir/features/Shared/presentation/dv_page_head.dart';
import 'package:dvir/features/Shared/presentation/dv_scaffold.dart';
import 'package:dvir/features/Shared/presentation/dv_section_title.dart';
import 'package:dvir/features/Shared/presentation/dv_tiles_skeleton.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every date still ahead, across every object, by how near it is — what the
/// line on «Мої об'єкти» opens.
///
/// Not grouped by object like the papers and phones tabs: the question here
/// is what comes first, wherever it is. And not composed from the per-object
/// lists like those tabs are, because a reminder can sit on a room inside a
/// house, which the list of objects does not reach.
class SoonScreen extends ConsumerStatefulWidget {
  const SoonScreen({super.key});

  @override
  ConsumerState<SoonScreen> createState() => _SoonScreenState();
}

class _SoonScreenState extends ConsumerState<SoonScreen> {
  // Every object a row has come from while the screen is open, not only those
  // still on it. A one-off marked done leaves the list, and with it would go
  // the listener keeping its object's actions alive — «Скасувати» on the toast
  // would then find them disposed and do nothing.
  final Set<ScopeRef> _listened = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reminders = ref.watch(openRemindersProvider);

    _listened.addAll([
      for (final one in reminders.value ?? const <ObjectReminder>[]) one.scope,
    ]);
    for (final scope in _listened) {
      ref.listen(
        reminderActionsProvider(scope),
        (previous, next) => next.showFailure(context, ref),
      );
    }

    return DvScaffold(
      appBar: const DvAppBar(title: ''),
      body: Column(
        children: [
          DvPageHead(l10n.reminders, count: reminders.value?.length),
          Expanded(
            child: DvAsyncView<List<ObjectReminder>>(
              value: reminders,
              skeleton: Padding(
                padding: context.pagePadding,
                child: const DvTilesSkeleton(),
              ),
              onRetry: () => ref.invalidate(openRemindersProvider),
              builder: (context, reminders) => reminders.isEmpty
                  ? DvEmptyView.page(
                      message: l10n.remindersAheadEmpty,
                      icon: AppIcons.date,
                    )
                  : _Groups(reminders: reminders),
            ),
          ),
        ],
      ),
    );
  }
}

class _Groups extends ConsumerWidget {
  const _Groups({required this.reminders});

  final List<ObjectReminder> reminders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(todayProvider);

    // Read nearest first, so each group is already in order.
    List<ObjectReminder> withStatus(ReminderStatus status) => [
      for (final one in reminders)
        if (one.reminder.statusOn(now) == status) one,
    ];

    final groups = [
      (l10n.remindersOverdue, withStatus(ReminderStatus.overdue)),
      (l10n.remindersSoon, withStatus(ReminderStatus.soon)),
      (l10n.remindersLater, withStatus(ReminderStatus.later)),
    ].where((group) => group.$2.isNotEmpty).toList();

    return ListView(
      padding: context.pagePadding,
      children: [
        for (final (index, (title, members)) in groups.indexed) ...[
          // A group that opens the page needs no gap above it.
          if (index > 0) const SizedBox(height: AppSpacing.xl),
          DvSectionTitle(title, count: members.length),
          for (final (row, one) in members.indexed) ...[
            if (row > 0) const DvDivider(),
            _Row(item: one),
          ],
        ],
      ],
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.item});

  final ObjectReminder item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = this.item;
    final parentLabel = item.parentLabel;

    return ReminderTile(
      scope: item.scope,
      reminder: item.reminder,
      canEdit: ref.watch(isUnitKeeperProvider(item.scope.id)),
      // A path, not another «·»: the row already joins object, date and
      // repeat with those.
      objectLabel: parentLabel == null
          ? item.objectLabel
          : '$parentLabel › ${item.objectLabel}',
    );
  }
}
