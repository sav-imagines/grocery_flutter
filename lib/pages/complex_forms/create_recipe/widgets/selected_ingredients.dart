import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:grocery_flutter/components/ingredient_card.dart';
import 'package:grocery_flutter/models/grocery_list_item_display.dart';

class SelectedIngredients extends StatelessWidget {
  final List<GroceryListItemDisplay> selectedIngredients;
  final void Function(GroceryListItemDisplay) onRemoveItem;
  final void Function(int) onDecrementItem;
  final void Function(int) onIncrementItem;

  const SelectedIngredients({
    super.key,
    required this.selectedIngredients,
    required this.onRemoveItem,
    required this.onDecrementItem,
    required this.onIncrementItem,
  });

  @override
  Widget build(BuildContext context) => Column(
    children:
        selectedIngredients
            .mapIndexed(
              (i, e) => IngredientCard(
                info: e.toShortItem(),
                onRemove: () => onRemoveItem(e),
                onDecrement: () => onDecrementItem(i),
                onIncrement: () => onIncrementItem(i),
                onLongpress: null,
              ),
            )
            .toList(),
  );
}
