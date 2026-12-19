import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/http/recipe/recipe_controller.dart';
import 'package:grocery_flutter/models/recipe_info.dart';

class RecipePreviewMBS extends ConsumerWidget {
  final RecipeInfo item;

  const RecipePreviewMBS({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(getPictureProvider(item.pictureName!));
    final ingredients = ref.watch(getIngredientsProvider(item.id));

    return Padding(
      padding: EdgeInsets.all(10),
      child: Column(
        children: [
          Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
          Text(item.description, style: Theme.of(context).textTheme.bodyLarge),
          switch (image) {
            AsyncData(:final value) when value.isEmpty => const Icon(
              Icons.broken_image_rounded,
              size: 200,
            ),
            AsyncData(:final value) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.hardEdge,
              child: Image.memory(width: 200, value),
            ),
            AsyncLoading() => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.hardEdge,
              child: const CircularProgressIndicator(),
            ),
            AsyncError(:final error) => ErrorWidget(error),
          },
          switch (ingredients) {
            AsyncData(:final value) => Expanded(
              child: ListView(
                children:
                    value
                        .map(
                          (ingredient) => Row(
                            children:
                                [
                                  SizedBox(
                                    width: 60,
                                    child: Text(ingredient.quantity.toString()),
                                  ),
                                  Text(ingredient.name),
                                ].toList(),
                          ),
                        )
                        .toList(),
              ),
            ),
            AsyncError(:final error) => ErrorWidget(error),
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
          },
          Text(item.steps, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
