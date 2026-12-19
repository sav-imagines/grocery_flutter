import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/search_result_card.dart';
import 'package:grocery_flutter/models/grocery_list_item_display.dart';

class IngredientSelection extends StatelessWidget {
  final AsyncValue<List<GroceryListItemDisplay>> searchIngredientsResults;
  final void Function(GroceryListItemDisplay) onAddItem;

  const IngredientSelection({
    super.key,
    required this.searchIngredientsResults,
    required this.onAddItem,
  });

  @override
  Widget build(BuildContext context) => switch (searchIngredientsResults) {
    AsyncData(:final value) when value.isEmpty => const Center(
      child: Text("No search results for that query."),
    ),
    AsyncData(:final value) => Column(
      children:
          value
              .map<Widget>(
                (e) => SearchResultCard(
                  info: e,
                  onAdd: () {
                    onAddItem(e);
                  },
                ),
              )
              .toList(),
    ),
    _ => const Center(child: CircularProgressIndicator()),
  };
}
