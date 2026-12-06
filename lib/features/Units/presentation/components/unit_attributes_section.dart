import 'package:dvir/app/icons.dart';
import 'package:dvir/app/routes.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/async_value_x.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Members/application/unit_members_controller.dart';
import 'package:dvir/features/Shared/presentation/dv_async_view.dart';
import 'package:dvir/features/Shared/presentation/dv_divider.dart';
import 'package:dvir/features/Shared/presentation/dv_empty_view.dart';
import 'package:dvir/features/Shared/presentation/dv_section_title.dart';
import 'package:dvir/features/Shared/presentation/dv_text_button.dart';
import 'package:dvir/features/Shared/presentation/dv_tiles_skeleton.dart';
import 'package:dvir/features/Units/application/unit_attributes_controller.dart';
import 'package:dvir/features/Units/domain/models/unit_attribute.dart';
import 'package:dvir/features/Units/domain/unit_fact_shelf.dart';
import 'package:dvir/features/Units/presentation/components/unit_attribute_sheet.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How much of the record the hub shows before sending the reader to the
/// screen that holds all of it.
///
/// The hub is one column of sections — what the object is, who can get in, what
/// is inside it, who lives here — and a record of fifteen facts pushes the last
/// three off the screen. Five is enough to read as a record rather than a
/// teaser.
const int unitAttributesPreview = 5;

/// The record an object keeps about itself — the facts its keeper wrote down.
///
/// Heading and list live together here rather than being composed in the hub,
/// because what the heading offers depends on the same answer the rows do:
/// whoever may add a fact is whoever may edit one.
///
/// One card, as documents and contacts are: drawn straight on the page the
/// pairs ran into the ground and into each other. Inside it the numbers stand
/// large on one line and the words follow as rows — see `shelveUnitFacts` —
/// less the first number, which the object's card above already sets larger.
/// Adding is the card's last row, where the next fact will appear, so it is
/// there however many facts there are; rewording, dropping and reordering live
/// behind "Усі", on the screen where the list is the screen.
class UnitAttributesSection extends ConsumerWidget {
  const UnitAttributesSection({required this.unitId, super.key});

  final String unitId;

  /// Opens the sheet that writes one fact down, and files what comes back.
  ///
  /// Static because three places offer the same first step — this section, the
  /// start block of an empty object, and the record's own screen — and three
  /// copies of these four lines are three places for a draft to be dropped on
  /// the floor.
  static Future<void> add(
    BuildContext context,
    WidgetRef ref,
    String unitId,
  ) async {
    // Both read before the sheet: after the await this ref may no longer be
    // the one the row was built with.
    final actions = ref.read(unitAttributeActionsProvider(unitId).notifier);
    final written = ref.read(unitAttributesProvider(unitId)).value ?? const [];

    final draft = await UnitAttributeSheet.open(
      context,
      taken: [for (final attribute in written) attribute.name],
    );
    if (draft == null) return;

    await actions.add(name: draft.name, value: draft.value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unitId = this.unitId;
    final canEdit = ref.watch(isUnitKeeperProvider(unitId));
    final count = ref.watch(unitAttributesProvider(unitId)).value?.length;

    // The actions are fired from callbacks and watched by nobody, so this
    // subscription is what keeps them alive long enough to answer — and what
    // carries a refusal from the database to the user.
    ref.listen(
      unitAttributeActionsProvider(unitId),
      (previous, next) => next.showFailure(context, ref),
    );

    return Column(
      children: [
        DvSectionTitle(
          l10n.unitAttributes,
          count: count,
          action: switch ((canEdit, count)) {
            // A tenant reads the whole record too; the screen behind "Усі"
            // offers them no handle and no menu.
            (_, final int count) when count > 0 => (
              label: l10n.unitAttributesAll,
              onPressed: () =>
                  context.push(AppRoutes.unitAttributesPath(unitId)),
            ),
            // No card yet to carry an add row, so the heading does.
            (true, _) => (
              label: l10n.unitAddCta,
              onPressed: () => add(context, ref, unitId),
            ),
            (false, _) => null,
          },
        ),
        _AttributesPreview(unitId: unitId, canEdit: canEdit),
      ],
    );
  }
}

class _AttributesPreview extends ConsumerWidget {
  const _AttributesPreview({required this.unitId, required this.canEdit});

  final String unitId;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unitId = this.unitId;
    final canEdit = this.canEdit;

    return DvAsyncView<List<UnitAttribute>>(
      value: ref.watch(unitAttributesProvider(unitId)),
      skeleton: const DvTilesSkeleton(),
      onRetry: () => ref.invalidate(unitAttributesProvider(unitId)),
      builder: (context, attributes) {
        if (attributes.isEmpty) {
          return DvEmptyView(message: l10n.unitAttributesEmpty);
        }

        final shelf = shelveUnitFacts(
          attributes,
          limit: unitAttributesPreview,
          withoutLead: true,
        );
        final hasFigures = shelf.figures.isNotEmpty;

        return DecoratedBox(
          decoration: AppSurfaces.card(context.colorScheme),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasFigures) _Figures(figures: shelf.figures),
              for (final (index, attribute) in shelf.rows.indexed)
                _FactPair(
                  attribute: attribute,
                  divided: hasFigures || index > 0,
                ),
              if (canEdit) ...[
                const DvDivider(),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xs,
                    ),
                    child: DvTextButton(
                      label: l10n.unitAttributeAdd,
                      icon: AppIcons.add,
                      onPressed: () =>
                          UnitAttributesSection.add(context, ref, unitId),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The numbers of the record on one line, each in a third of it.
///
/// Thirds whatever the count, so one figure or two stand at the left where the
/// eye starts rather than stretching across the card, and the line looks the
/// same on every object that has three.
class _Figures extends StatelessWidget {
  const _Figures({required this.figures});

  final List<UnitFactFigure> figures;

  @override
  Widget build(BuildContext context) {
    final figures = this.figures;
    final line = context.colorScheme.outlineVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var slot = 0; slot < unitFactFigureSlots; slot++)
              Expanded(
                child: switch (figures.elementAtOrNull(slot)) {
                  final figure? => DecoratedBox(
                    decoration: BoxDecoration(
                      border: slot == 0
                          ? null
                          : Border(left: BorderSide(color: line)),
                    ),
                    child: _Figure(figure: figure),
                  ),
                  null => const SizedBox.shrink(),
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.figure});

  final UnitFactFigure figure;

  @override
  Widget build(BuildContext context) {
    final figure = this.figure;
    final scheme = context.colorScheme;
    final text = context.textTheme;

    return Padding(
      // Less on the trailing side: a third of a phone is narrow, and a
      // one-word name like "Поверховість" needs every point of it not to
      // break in the middle of the word.
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          // Scaled down rather than wrapped: a figure broken over two lines
          // stops reading as one number. The shelf's length cap makes this
          // rare; it is here for the 1.4 text scale.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                text: figure.number,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                children: [
                  if (figure.unit.isNotEmpty)
                    TextSpan(text: ' ${figure.unit}', style: text.titleSmall),
                ],
              ),
              maxLines: 1,
            ),
          ),
          Text(
            figure.fact.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// One fact as a pair: its name on the left, its value on the right, and a
/// hairline above it when something stands above it in the card.
class _FactPair extends StatelessWidget {
  const _FactPair({required this.attribute, required this.divided});

  final UnitAttribute attribute;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final attribute = this.attribute;
    final scheme = context.colorScheme;
    final text = context.textTheme;

    return Column(
      children: [
        if (divided) const DvDivider(),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: Text(
                  attribute.name,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              // A value is free text and may run long — "газовий котел
              // Vaillant, заміна 2021" — so it wraps under itself, right-aligned,
              // rather than pushing the name off the line.
              // Aligned inside its share of the line rather than sized to its
              // text: a Flexible alone leaves the value standing in the middle
              // of the row with the spare width after it.
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    attribute.value,
                    textAlign: TextAlign.end,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
