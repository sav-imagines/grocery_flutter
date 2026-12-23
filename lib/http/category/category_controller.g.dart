// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(getCategories)
final getCategoriesProvider = GetCategoriesProvider._();

final class GetCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Iterable<ShortCategory>>,
          Iterable<ShortCategory>,
          FutureOr<Iterable<ShortCategory>>
        >
    with
        $FutureModifier<Iterable<ShortCategory>>,
        $FutureProvider<Iterable<ShortCategory>> {
  GetCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<Iterable<ShortCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Iterable<ShortCategory>> create(Ref ref) {
    return getCategories(ref);
  }
}

String _$getCategoriesHash() => r'22bb361ba89b10084f5b20ecc4217840506a49c7';
