import 'dart:io';

import 'package:dvir/core/error/failures.dart';
import 'package:dvir/core/logging/app_logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_file_saver.g.dart';

/// Putting a written copy wherever on the phone the person chooses (Base).
///
/// Its own data source for the reason `BackupFilePicker` is one: it talks to a
/// platform plugin, and anything that uses it has to be testable without one.
abstract interface class BackupFileSaver {
  /// True once [file] was saved, false when the person backed out.
  Future<bool> save(File file);
}

class BackupFileSaverImpl implements BackupFileSaver {
  const BackupFileSaverImpl();

  @override
  Future<bool> save(File file) async {
    try {
      // The path and not the bytes, for the reason the picker hands back a
      // path: the plugin copies a file of any size as a stream.
      final saved = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(
          sourceFilePath: file.path,
          fileName: p.basename(file.path),
        ),
      );

      return saved != null;
    } on PlatformException catch (error) {
      appLogger.w('The backup could not be saved: ${error.code}');

      // Whatever the plugin's code, the person sees one thing: the copy is
      // not where they put it. Lack of space is the likely cause on a phone.
      throw const BackupFailure(BackupFailureReason.cannotWrite);
    }
  }
}

@Riverpod(keepAlive: true)
BackupFileSaver backupFileSaver(Ref ref) => const BackupFileSaverImpl();
