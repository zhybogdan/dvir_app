import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/features/Documents/application/documents_controller.dart';
import 'package:dvir/features/Documents/domain/models/document.dart';
import 'package:dvir/features/Documents/presentation/components/document_tile.dart';
import 'package:dvir/features/Documents/presentation/document_add_flow.dart';
import 'package:dvir/features/Home/application/my_scopes_controller.dart';
import 'package:dvir/features/Home/application/object_groups.dart';
import 'package:dvir/features/Home/application/writable_objects.dart';
import 'package:dvir/features/Home/presentation/object_picker.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_app_bar.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_empty_view.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_button.dart';
import 'package:dvir/features/Shared/presentation/dv_page_head.dart';
import 'package:dvir/features/Shared/presentation/dv_scaffold.dart';
import 'package:dvir/features/Shared/presentation/dv_section_title.dart';
import 'package:dvir/features/Shared/presentation/dv_tiles_skeleton.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Every paper the household keeps, for when the question is "where is the
/// contract" rather than "what does this house hold".
///
/// Grouped by object under its name, in the order the objects are listed. A
/// paper still belongs to an object, so adding one from here asks which before
/// the file is picked — and does not ask where there is only one to choose.
class AllDocumentsScreen extends ConsumerWidget {
  const AllDocumentsScreen({super.key});

  static Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    List<WritableObject> objects,
  ) async {
    final unit = await ObjectPicker.choose(context, objects);
    if (unit == null || !context.mounted) return;

    await DocumentAddFlow.start(context, ref, ScopeRef.unit(unit.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final writable = ref.watch(writableObjectsProvider).value ?? const [];
    final groups = ref.watch(allDocumentsProvider);

    // The actions are fired from callbacks and watched by nobody, so these
    // subscriptions keep them alive long enough to answer. Here rather than on
    // each group: an object with no papers yet has no group, and its actions
    // would be disposed while the file picker was open. The groups count too,
    // because a tenant opens papers through the same actions without being
    // able to add any.
    final listened = <String>{
      for (final object in writable) object.unit.id,
      for (final group in groups.value ?? const []) group.unit.id,
    };
    for (final unitId in listened) {
      ref.listen(
        documentActionsProvider(ScopeRef.unit(unitId)),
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
          DvPageHead(l10n.documents),
          Expanded(
            child: DvAsyncView<List<ObjectGroup<Document>>>(
              value: groups,
              skeleton: Padding(
                padding: context.pagePadding,
                child: const DvTilesSkeleton(),
              ),
              // The whole family, because the list that failed could be any
              // object's; and the scopes, in case it was the list of objects itself.
              onRetry: () => ref
                ..invalidate(myScopesProvider)
                ..invalidate(documentsProvider),
              builder: (context, groups) => groups.isEmpty
                  ? DvEmptyView.page(
                      message: l10n.allDocumentsEmpty,
                      icon: AppIcons.documentGeneric,
                    )
                  : ListView(
                      padding: context.pagePadding,
                      children: [
                        for (final (index, group) in groups.indexed) ...[
                          if (index > 0) const SizedBox(height: AppSpacing.xl),
                          _ObjectPapers(group: group),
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

/// One object's papers, under the object's name.
class _ObjectPapers extends ConsumerWidget {
  const _ObjectPapers({required this.group});

  final ObjectGroup<Document> group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = this.group;
    final scope = ScopeRef.unit(group.unit.id);
    final canEdit = ref.watch(isUnitKeeperProvider(group.unit.id));

    return Column(
      children: [
        DvSectionTitle(group.unit.label, count: group.items.length),
        for (final document in group.items)
          DocumentTile(scope: scope, document: document, canEdit: canEdit),
      ],
    );
  }
}
