import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/features/Documents/application/documents_controller.dart';
import 'package:dvir/features/Documents/domain/models/document.dart';
import 'package:dvir/features/Documents/presentation/components/document_thumbnail.dart';
import 'package:dvir/features/Documents/presentation/components/document_title_sheet.dart';
import 'package:dvir/features/Documents/presentation/document_l10n.dart';
import 'package:dvir/features/Reminders/presentation/components/reminders_section.dart';
import 'package:dvir/features/Shared/domain/types/scope_ref.dart';
import 'package:dvir/features/Shared/presentation/dv_confirm_dialog.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_badge.dart';
import 'package:dvir/features/Shared/presentation/dv_menu.dart';
import 'package:dvir/features/Shared/presentation/dv_tile.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One stored file, and whatever may be done to it.
///
/// Shared by the object's list of papers and by the tab holding everybody's,
/// so the two cannot drift into different rows for the same file. Full size
/// rather than dense: both are screens that *are* a list.
class DocumentTile extends ConsumerWidget {
  const DocumentTile({
    required this.scope,
    required this.document,
    required this.canEdit,
    super.key,
    this.showAddedOn = true,
  });

  final ScopeRef scope;
  final Document document;

  /// Whether the person looking keeps this scope's papers.
  final bool canEdit;

  /// Whether the row says the day it was added. Off where a month heading
  /// above it already says when — the same date twice is a line read for
  /// nothing.
  final bool showAddedOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scope = this.scope;
    final document = this.document;
    final subtitle = documentSubtitle(document, l10n);

    return DvTile(
      title: document.title,
      subtitle: subtitle.isEmpty ? null : subtitle,
      caption: showAddedOn ? documentAddedOn(document.createdAt, l10n) : null,
      leading: SizedBox.square(
        dimension: 44,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: DocumentThumbnail(
            document: document,
            fallback: DvIconBadge(icon: documentIcon(document)),
          ),
        ),
      ),
      // Opening is offered to everyone who can see the row: reading the papers
      // is what a tenant is here for.
      onTap: () =>
          ref.read(documentActionsProvider(scope).notifier).open(document),
      trailing: canEdit
          ? _DocumentMenu(scope: scope, document: document)
          : null,
    );
  }

  /// Sending the file, setting a reminder of its date, renaming it, or
  /// dropping it and the object behind it —
  /// the items of its menu.
  ///
  /// Static so a paper drawn as a tile in the hub's row, which has no room for
  /// three dots and opens the same menu on a long press, offers exactly what
  /// this row does rather than a second copy of it.
  static List<DvMenuItem> actionsFor(
    BuildContext context,
    WidgetRef ref, {
    required ScopeRef scope,
    required Document document,
  }) {
    final l10n = AppLocalizations.of(context);

    // Held before the sheet and the dialog: after an await the ref may no
    // longer be the one this row was built with.
    final actions = ref.read(documentActionsProvider(scope).notifier);

    Future<void> rename() async {
      final title = await DocumentTitleSheet.open(
        context,
        title: document.title,
        isNew: false,
      );
      if (title == null) return;

      await actions.rename(id: document.id, title: title);
    }

    Future<void> remove() async {
      final confirmed = await DvConfirmDialog.ask(
        context,
        title: l10n.deleteDocumentTitle,
        message: l10n.deleteDocumentBody(document.title),
        confirmLabel: l10n.deleteDocument,
        icon: AppIcons.delete,
      );
      if (!confirmed) return;

      await actions.remove(document);
    }

    return [
      DvMenuItem(
        label: l10n.shareDocument,
        icon: AppIcons.share,
        onSelected: () => actions.share(document),
      ),
      // A policy or a warranty is where the date is written, so this is where
      // the reminder of it is asked for.
      DvMenuItem(
        label: l10n.remindAboutDocument,
        icon: AppIcons.due,
        onSelected: () => RemindersSection.addFromDocument(
          context,
          ref,
          scope: scope,
          documentId: document.id,
          title: document.title,
        ),
      ),
      DvMenuItem(
        label: l10n.editDocument,
        icon: AppIcons.edit,
        onSelected: rename,
      ),
      DvMenuItem(
        label: l10n.deleteDocument,
        icon: AppIcons.delete,
        onSelected: remove,
        isDestructive: true,
      ),
    ];
  }
}

class _DocumentMenu extends ConsumerWidget {
  const _DocumentMenu({required this.scope, required this.document});

  final ScopeRef scope;
  final Document document;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DvMenu(
    tooltip: AppLocalizations.of(context).moreActions,
    items: DocumentTile.actionsFor(
      context,
      ref,
      scope: scope,
      document: document,
    ),
  );
}
