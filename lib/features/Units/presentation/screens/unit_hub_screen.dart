import 'package:dvir/app/icons.dart';
import 'package:dvir/app/routes.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/config/app_capabilities.dart';
import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/features/Contacts/application/contacts_controller.dart';
import 'package:dvir/features/Contacts/presentation/components/contacts_section.dart';
import 'package:dvir/features/Documents/application/documents_controller.dart';
import 'package:dvir/features/Documents/presentation/components/documents_section.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Reminders/application/reminders_controller.dart';
import 'package:dvir/features/Reminders/presentation/components/reminders_section.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_app_bar.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_button.dart';
import 'package:dvir/features/Shared/presentation/dv_page_head.dart';
import 'package:dvir/features/Shared/presentation/dv_scaffold.dart';
import 'package:dvir/features/Shared/presentation/dv_shimmer.dart';
import 'package:dvir/features/Units/application/unit_actions_controller.dart';
import 'package:dvir/features/Units/application/unit_attributes_controller.dart';
import 'package:dvir/features/Units/application/unit_children_controller.dart';
import 'package:dvir/features/Units/application/unit_controller.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/unit_nesting.dart';
import 'package:dvir/features/Units/presentation/components/unit_attributes_section.dart';
import 'package:dvir/features/Units/presentation/components/unit_children_section.dart';
import 'package:dvir/features/Units/presentation/components/unit_hero_card.dart';
import 'package:dvir/features/Units/presentation/components/unit_invite_section.dart';
import 'package:dvir/features/Units/presentation/components/unit_menu.dart';
import 'package:dvir/features/Units/presentation/components/unit_people_section.dart';
import 'package:dvir/features/Units/presentation/components/unit_start_block.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that belongs to one object, on one screen.
///
/// The object is a place you enter, not a row you read: its specs, the people
/// attached to it and the code that lets more of them in. Documents, meters and
/// expenses join this screen as their phases land — each of those tables hangs
/// off the same `unit_id`, so the hub grows by a section rather than by a
/// subsystem.
///
/// Each section is a component of its own under `presentation/components/`.
/// What is left here is the order they appear in and what the screen as a whole
/// waits for.
class UnitHubScreen extends ConsumerWidget {
  const UnitHubScreen({required this.unitId, super.key});

  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unitId = this.unitId;
    final unit = ref.watch(unitProvider(unitId));
    final isOwner = ref.watch(isUnitOwnerProvider(unitId));

    final l10n = AppLocalizations.of(context);
    final loaded = unit.value;

    ref
      ..listen(
        unitActionsProvider(unitId),
        (previous, next) => next.showFailure(context, ref),
      )
      ..listen(
        unitMemberModerationProvider(unitId),
        (previous, next) => next.showFailure(context, ref),
      );

    return DvScaffold(
      // The one page that scrolls whole, its heading included, so the one
      // where something passes under the bar's glass.
      scrollsUnderAppBar: true,
      appBar: DvAppBar(
        glass: true,
        // The name is on the page, under the bar: the bar is left to the
        // controls that act on the object.
        title: '',
        actions: [
          if (isOwner && loaded != null) ...[
            DvIconButton(
              onPressed: () => context.push(AppRoutes.unitEditPath(unitId)),
              icon: AppIcons.edit,
              tooltip: l10n.unitEditTitle,
            ),
            UnitMenu(unit: loaded),
          ],
        ],
      ),
      body: DvAsyncView<Unit>(
        value: unit,
        skeleton: const _HubSkeleton(),
        onRetry: () => ref.invalidate(unitProvider(unitId)),
        builder: (context, unit) => _Hub(unit: unit),
      ),
    );
  }
}

class _Hub extends ConsumerWidget {
  const _Hub({required this.unit});

  final Unit unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = this.unit;
    final isOwner = ref.watch(isUnitOwnerProvider(unit.id));
    // Both sections below are about other people. A build that has none would
    // otherwise offer a code nobody can use and a list with only its reader in
    // it.
    final people = ref.watch(appCapabilitiesProvider).people;
    final scope = ScopeRef.unit(unit.id);

    // What the object holds, in the sections that make up its record. The
    // start block stands in for all of them only while every one of them is
    // *known* to be empty: a list that has not loaded yet is not empty, and a
    // block that flashes on every open is worse than no block at all. Phones
    // count only where they are kept: a number left in a garage from before
    // must not hold back a block whose screen has no place to show it.
    final record = <AsyncValue<List<Object>>>[
      ref.watch(unitAttributesProvider(unit.id)),
      ref.watch(documentsProvider(scope)),
      // A reminder alone is a record too: without it here, the first one set
      // on an empty object would sit behind the start block, unseen.
      ref.watch(remindersProvider(scope)),
      if (canHoldContacts(unit)) ref.watch(contactsProvider(scope)),
      ref.watch(unitChildrenProvider(unit.id)),
    ];
    final isUntouched = record.every((value) => value.value?.isEmpty ?? false);
    final isKeeper = ref.watch(isUnitKeeperProvider(unit.id));
    // A reader who may not write gets the ordinary screen: the block is three
    // first moves, and none of them is theirs to make.
    final showStart = isUntouched && isKeeper;

    final underBar = MediaQuery.paddingOf(context).top;

    return RefreshIndicator(
      // Below the bar, or the spinner is pulled out from behind the glass.
      edgeOffset: underBar,
      onRefresh: () async {
        ref
          ..invalidate(unitProvider(unit.id))
          ..invalidate(unitMembersProvider(unit.id))
          ..invalidate(unitAttributesProvider(unit.id))
          ..invalidate(documentsProvider(ScopeRef.unit(unit.id)))
          ..invalidate(remindersProvider(ScopeRef.unit(unit.id)))
          ..invalidate(contactsProvider(ScopeRef.unit(unit.id)))
          ..invalidate(unitChildrenProvider(unit.id));
      },
      child: ListView(
        padding: context.pagePadding.copyWith(
          top: underBar + DvPageHead.topGap,
        ),
        children: [
          UnitHeroCard(unit: unit, actions: isKeeper && !showStart),
          const SizedBox(height: AppSpacing.xl),
          if (showStart)
            UnitStartBlock(unit: unit)
          else ...[
            UnitAttributesSection(unitId: unit.id),
            const SizedBox(height: AppSpacing.xl),
            DocumentsSection(unitId: unit.id),
            const SizedBox(height: AppSpacing.xl),
            RemindersSection(unitId: unit.id),
            const SizedBox(height: AppSpacing.xl),
            // Before the phones, as drawn: what stands inside is part of what
            // the place is, and the numbers are what is called about it.
            UnitChildrenSection(
              unitId: unit.id,
              canAdd: isOwner && canHoldChildren(unit.type),
            ),
            if (canHoldContacts(unit)) ...[
              const SizedBox(height: AppSpacing.xl),
              ContactsSection(unitId: unit.id),
            ],
            if (isOwner && people) ...[
              const SizedBox(height: AppSpacing.xl),
              UnitInviteSection(unit: unit),
            ],
            if (people) ...[
              const SizedBox(height: AppSpacing.xl),
              UnitPeopleSection(unitId: unit.id),
            ],
          ],
        ],
      ),
    );
  }
}

class _HubSkeleton extends StatelessWidget {
  const _HubSkeleton();

  @override
  Widget build(BuildContext context) {
    return DvShimmer(
      child: Padding(
        padding: const EdgeInsets.all(
          AppSpacing.lg,
        ).copyWith(top: AppSpacing.lg + MediaQuery.paddingOf(context).top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            DvSkeletonBox(height: 240, radius: AppRadius.xl),
            DvSkeletonBox(height: 76, radius: AppRadius.xl),
          ],
        ),
      ),
    );
  }
}
