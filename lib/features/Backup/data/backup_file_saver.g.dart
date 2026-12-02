// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_file_saver.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(backupFileSaver)
final backupFileSaverProvider = BackupFileSaverProvider._();

final class BackupFileSaverProvider
    extends
        $FunctionalProvider<BackupFileSaver, BackupFileSaver, BackupFileSaver>
    with $Provider<BackupFileSaver> {
  BackupFileSaverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupFileSaverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupFileSaverHash();

  @$internal
  @override
  $ProviderElement<BackupFileSaver> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupFileSaver create(Ref ref) {
    return backupFileSaver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupFileSaver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupFileSaver>(value),
    );
  }
}

String _$backupFileSaverHash() => r'ab72dc8177bd22ca1dca168c045186ab0913ea74';
