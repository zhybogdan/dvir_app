import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Documents/presentation/document_add_flow.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_button.dart';
import 'package:dvir/features/Units/application/unit_attributes_controller.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/domain/unit_fact_shelf.dart';
import 'package:dvir/features/Units/presentation/components/unit_attributes_section.dart';
import 'package:dvir/features/Units/presentation/components/unit_head.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The object itself, as the first thing on its screen: what it is called and
/// where it stands, the one number that says most about it, and the two things
/// most often added to it (direction B, 2026-12-06).
///
/// The figure is the record's own first number — the keeper decides which by
/// the order the facts are dragged into — so nothing here is chosen for them.
/// No number among the facts, no figure: the card is shorter rather than
/// carrying a dash where a quantity would be.
///
/// [actions] is off while the start block is on screen, which offers the same
/// first moves in more words, and for whoever may only read the record.
class UnitHeroCard extends ConsumerWidget {
  const UnitHeroCard({required this.unit, required this.actions, super.key});

  final Unit unit;
  final bool actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unit = this.unit;
    final unitId = unit.id;
    final facts = ref.watch(unitAttributesProvider(unitId)).value ?? const [];
    final figure = leadUnitFact(facts, limit: unitAttributesPreview);

    return DecoratedBox(
      decoration: AppSurfaces.card(context.colorScheme),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UnitHead(unit: unit),
            if (figure != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _Figure(figure: figure),
            ],
            if (actions) ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: DvButton.ink(
                      label: l10n.unitHeroAddDocument,
                      icon: AppIcons.add,
                      onPressed: () => DocumentAddFlow.start(
                        context,
                        ref,
                        ScopeRef.unit(unitId),
                      ),
                    ),
                  ),
                  Expanded(
                    child: DvButton.tonal(
                      label: l10n.unitHeroAddFact,
                      icon: AppIcons.add,
                      onPressed: () =>
                          UnitAttributesSection.add(context, ref, unitId),
                    ),
                  ),
                ],
              ),
            ],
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
    final text = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        // Scaled down rather than wrapped, as on the facts' own line: a number
        // broken in two stops reading as one. Here only the 1.4 text scale
        // gets it that far.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text.rich(
            TextSpan(
              text: figure.number,
              style: text.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                height: 1,
              ),
              children: [
                if (figure.unit.isNotEmpty)
                  TextSpan(
                    text: ' ${figure.unit}',
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
          ),
        ),
        Text(
          figure.fact.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
