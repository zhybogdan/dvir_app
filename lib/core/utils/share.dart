import 'package:share_plus/share_plus.dart';

/// Opens the platform share sheet with plain [text].
///
/// Single wrapper over share_plus so call sites never touch the package API
/// directly and it can be swapped or extended (subject, files) in one place.
Future<void> shareText(String text) =>
    SharePlus.instance.share(ShareParams(text: text));

/// Hands the file at [path] to whatever the person shares with.
///
/// True unless the sheet was closed without choosing anything. Where the
/// platform cannot tell, that is true as well: a copy that might have been
/// saved is not one to nag about.
///
/// One of two ways out of the app for a backup. The other is the system save
/// dialog (`BackupFileSaver`), because many share sheets have no entry that
/// keeps a file on the device itself.
Future<bool> shareFile(String path) async {
  final result = await SharePlus.instance.share(
    ShareParams(files: [XFile(path)]),
  );

  return result.status != ShareResultStatus.dismissed;
}
