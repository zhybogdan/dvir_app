// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'writable_objects.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(writableObjects)
final writableObjectsProvider = WritableObjectsProvider._();

final class WritableObjectsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WritableObject>>,
          AsyncValue<List<WritableObject>>,
          AsyncValue<List<WritableObject>>
        >
    with $Provider<AsyncValue<List<WritableObject>>> {
  WritableObjectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'writableObjectsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$writableObjectsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<WritableObject>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<WritableObject>> create(Ref ref) {
    return writableObjects(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<WritableObject>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<WritableObject>>>(
        value,
      ),
    );
  }
}

String _$writableObjectsHash() => r'48c4f621c8bad48ecce8be57790bdec4f579391a';
