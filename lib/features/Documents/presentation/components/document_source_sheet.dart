import 'package:dvir/app/icons.dart';
import 'package:dvir/features/Documents/data/document_picker.dart';
import 'package:dvir/features/Shared/presentation/dv_sheet.dart';
import 'package:dvir/features/Shared/presentation/dv_sheet_option.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Where the file is coming from — asked before any picker opens.
///
/// Three entries rather than one "add" that guesses: a person holding a paper
/// wants the camera, a person who already scanned it wants their files, and the
/// two live behind different system dialogs.
///
/// Drawn as three doors and not as a menu of words, because which one a person
/// takes depends on where the document physically is right now — that is what
/// the second line of each row says, and it is the only thing being chosen
/// here. The camera leads: someone with the paper in their hands is the case
/// this sheet exists for.
class DocumentSourceSheet extends StatelessWidget {
  const DocumentSourceSheet({super.key});

  /// Returns null when dismissed without choosing.
  static Future<DocumentSource?> open(BuildContext context) =>
      showModalBottomSheet<DocumentSource>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        routeSettings: const RouteSettings(name: 'DocumentSourceSheet'),
        builder: (context) => const DocumentSourceSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DvSheet(
      title: l10n.documentSourceTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Source(
            icon: AppIcons.sourceCamera,
            label: l10n.documentSourceCamera,
            hint: l10n.documentSourceCameraHint,
            source: DocumentSource.camera,
          ),
          _Source(
            icon: AppIcons.sourceGallery,
            label: l10n.documentSourceGallery,
            hint: l10n.documentSourceGalleryHint,
            source: DocumentSource.gallery,
          ),
          _Source(
            icon: AppIcons.sourceFiles,
            label: l10n.documentSourceFile,
            hint: l10n.documentSourceFileHint,
            source: DocumentSource.file,
          ),
        ],
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const _Source({
    required this.icon,
    required this.label,
    required this.hint,
    required this.source,
  });

  final IconData icon;

  final String label;

  /// When this door is the right one, in the person's own terms.
  final String hint;

  final DocumentSource source;

  @override
  Widget build(BuildContext context) {
    final source = this.source;

    return DvSheetOption(
      icon: icon,
      label: label,
      hint: hint,
      onTap: () => Navigator.of(context).pop(source),
    );
  }
}
