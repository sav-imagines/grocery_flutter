// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(getRequestedItems)
const getRequestedItemsProvider = GetRequestedItemsProvider._();

final class GetRequestedItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ShortItem>>,
          List<ShortItem>,
          FutureOr<List<ShortItem>>
        >
    with $FutureModifier<List<ShortItem>>, $FutureProvider<List<ShortItem>> {
  const GetRequestedItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getRequestedItemsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getRequestedItemsHash();

  @$internal
  @override
  $FutureProviderElement<List<ShortItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ShortItem>> create(Ref ref) {
    return getRequestedItems(ref);
  }
}

String _$getRequestedItemsHash() => r'007f2a755b640c484c28f8908a40fe315313c901';

@ProviderFor(deleteAllRequests)
const deleteAllRequestsProvider = DeleteAllRequestsProvider._();

final class DeleteAllRequestsProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  const DeleteAllRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteAllRequestsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteAllRequestsHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return deleteAllRequests(ref);
  }
}

String _$deleteAllRequestsHash() => r'9bb0c05e39f41f8d2220003fb376d781ebd5e148';
