import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Documents/presentation/document_add_flow.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_button.dart';
import 'package:dvir/features/Units/domain/models/unit.dart';
import 'package:dvir/features/Units/presentation/components/unit_attributes_section.dart';
import 'package:dvir/features/Units/presentation/components/unit_head.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The object itself, as the first thing on its screen: what it is called,
/// where it stands, and the two things most often added to it (direction B,
/// 2026-12-06).
///
/// No figure, though the drawing had one. On a real record the first number is
/// whatever was typed first — a year of building set large for no reason — and
/// lifting it out of the facts split one list in two (owner, 2026-12-06). The
/// numbers stay together in the record's own card below.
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

    return DecoratedBox(
      decoration: AppSurfaces.card(context.colorScheme),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UnitHead(unit: unit),
            if (actions) ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: DvButton.ink(
                      label: l10n.unitHeroAddDocument,
                      singleLine: true,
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
                      singleLine: true,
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
