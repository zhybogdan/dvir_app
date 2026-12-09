import 'package:dvir/app/icons.dart';
import 'package:dvir/app/routes.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Reminders/domain/due_summary.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_badge.dart';
import 'package:dvir/features/Shared/presentation/dv_tile.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One line over the list of objects while something is due: how much, and
/// what. It opens «Скоро».
///
/// Its colour follows the worst of it — the error red while anything is
/// overdue, the primary otherwise — and only the badge carries it, so the
/// line stays a row of the list rather than a banner over it.
class DueSignal extends StatelessWidget {
  const DueSignal({required this.summary, super.key});

  final DueSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = context.colorScheme;
    final summary = this.summary;
    final isOverdue = summary.overdue > 0;

    return DvTile(
      title: [
        if (isOverdue) l10n.dueOverdueCount(summary.overdue),
        if (summary.soon > 0) l10n.dueSoonCount(summary.soon),
      ].join(' · '),
      // The quiet one-line slot: ten titles must not grow the row.
      caption: summary.titles.join(', '),
      leading: DvIconBadge(
        icon: AppIcons.due,
        alarm: isOverdue
            ? (fill: scheme.error, glyph: scheme.onError)
            : (fill: scheme.primary, glyph: scheme.onPrimary),
      ),
      onTap: () => context.push(AppRoutes.soon),
    );
  }
}
