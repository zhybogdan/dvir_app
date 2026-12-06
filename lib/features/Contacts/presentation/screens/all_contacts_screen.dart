import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/features/Contacts/application/contacts_controller.dart';
import 'package:dvir/features/Contacts/domain/models/contact.dart';
import 'package:dvir/features/Contacts/presentation/components/contact_tile.dart';
import 'package:dvir/features/Contacts/presentation/components/contacts_section.dart';
import 'package:dvir/features/Home/application/my_scopes_controller.dart';
import 'package:dvir/features/Home/application/object_groups.dart';
import 'package:dvir/features/Home/application/writable_objects.dart';
import 'package:dvir/features/Home/presentation/object_picker.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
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
import 'package:dvir/features/Units/domain/unit_nesting.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every number the household keeps, for the moment something breaks and the
/// question is who to call, not which house it is.
///
/// Grouped by object under its name, the same shape as the papers tab. A
/// number belongs to an object that stands on its own, so adding one from
/// here asks which — and does not ask where there is only one to choose.
class AllContactsScreen extends ConsumerWidget {
  const AllContactsScreen({super.key});

  static Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    List<WritableObject> objects,
  ) async {
    final unit = await ObjectPicker.choose(context, objects);
    if (unit == null || !context.mounted) return;

    await ContactsSection.add(context, ref, unit.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Only what stands on its own: a number belongs to the house, not to
    // the garage inside it.
    final writable = [
      for (final object
          in ref.watch(writableObjectsProvider).value ??
              const <WritableObject>[])
        if (canHoldContacts(object.unit)) object,
    ];
    final groups = ref.watch(allContactsProvider);

    // The actions are fired from callbacks and watched by nobody, so these
    // subscriptions keep them alive long enough to answer. Here rather than on
    // each group: an object with no numbers yet has no group, and its actions
    // would be disposed while its sheet was still open — the number lost, and
    // the refusal with it. The groups count too, so a row is never left
    // without one whoever may edit it.
    final listened = <String>{
      for (final object in writable) object.unit.id,
      for (final group in groups.value ?? const []) group.unit.id,
    };
    for (final unitId in listened) {
      ref.listen(
        contactActionsProvider(ScopeRef.unit(unitId)),
        (previous, next) => next.showFailure(context, ref),
      );
    }

    return DvScaffold(
      // Kept even with nothing in it: without it the heading would sit a bar
      // higher here than on every screen this tab leads to.
      appBar: DvAppBar(
        title: '',
        actions: [
          if (writable.isNotEmpty)
            DvIconButton(
              onPressed: () => _add(context, ref, writable),
              icon: AppIcons.add,
              tooltip: l10n.unitAddCta,
            ),
        ],
      ),
      body: Column(
        children: [
          DvPageHead(l10n.contacts),
          Expanded(
            child: DvAsyncView<List<ObjectGroup<Contact>>>(
              value: groups,
              skeleton: Padding(
                padding: context.pagePadding,
                child: const DvTilesSkeleton(),
              ),
              // The whole family, because the list that failed could be any
              // object's; and the scopes, in case it was the list of objects itself.
              onRetry: () => ref
                ..invalidate(myScopesProvider)
                ..invalidate(contactsProvider),
              builder: (context, groups) => groups.isEmpty
                  ? DvEmptyView.page(
                      message: l10n.allContactsEmpty,
                      icon: AppIcons.call,
                    )
                  : ListView(
                      padding: context.pagePadding,
                      children: [
                        for (final (index, group) in groups.indexed) ...[
                          if (index > 0) const SizedBox(height: AppSpacing.xl),
                          _ObjectPhones(group: group),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One object's numbers, under the object's name.
class _ObjectPhones extends ConsumerWidget {
  const _ObjectPhones({required this.group});

  final ObjectGroup<Contact> group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = this.group;
    final scope = ScopeRef.unit(group.unit.id);
    final canEdit = ref.watch(isUnitKeeperProvider(group.unit.id));

    return Column(
      children: [
        DvSectionTitle(group.unit.label, count: group.items.length),
        for (final (index, contact) in group.items.indexed) ...[
          if (index > 0) const DvDivider(),
          ContactTile(scope: scope, contact: contact, canEdit: canEdit),
        ],
      ],
    );
  }
}
