import 'package:dvir/app/icons.dart';
import 'package:dvir/app/theme.dart';
import 'package:dvir/core/extensions/build_context_x.dart';
import 'package:dvir/features/Shared/presentation/dv_icon_badge.dart';
import 'package:dvir/features/Shared/presentation/dv_sheet.dart';
import 'package:dvir/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

enum BackupDestination { device, send }

/// Where a fresh copy goes — asked after the button, before anything is
/// written.
///
/// Two doors because one is not enough on Android: many share sheets have no
/// entry that keeps a file on the phone, and a person with no cloud and no
/// messenger would have nowhere to put the copy at all.
///
/// Drawn like the document source sheet, for the same reason: what is chosen
/// is a place, and the second line of each row says which.
class BackupDestinationSheet extends StatelessWidget {
  const BackupDestinationSheet({super.key});

  /// Returns null when dismissed without choosing.
  static Future<BackupDestination?> open(BuildContext context) =>
      showModalBottomSheet<BackupDestination>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        routeSettings: const RouteSettings(name: 'BackupDestinationSheet'),
        builder: (context) => const BackupDestinationSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DvSheet(
      title: l10n.backupDestinationTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Destination(
            icon: AppIcons.backupToDevice,
            label: l10n.backupDestinationDevice,
            hint: l10n.backupDestinationDeviceHint,
            destination: BackupDestination.device,
          ),
          _Destination(
            icon: AppIcons.backupSend,
            label: l10n.backupDestinationSend,
            hint: l10n.backupDestinationSendHint,
            destination: BackupDestination.send,
          ),
        ],
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.icon,
    required this.label,
    required this.hint,
    required this.destination,
  });

  final IconData icon;

  final String label;

  final String hint;

  final BackupDestination destination;

  @override
  Widget build(BuildContext context) {
    final destination = this.destination;
    final scheme = context.colorScheme;
    final styles = context.textTheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      leading: DvIconBadge(icon: icon),
      title: Text(label, style: styles.titleSmall),
      subtitle: Text(
        hint,
        style: styles.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      trailing: Icon(AppIcons.forward, color: scheme.onSurfaceVariant),
      onTap: () => Navigator.of(context).pop(destination),
    );
  }
}
