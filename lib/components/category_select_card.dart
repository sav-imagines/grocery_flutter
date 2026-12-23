import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/create_item_dialog.dart';
import 'package:grocery_flutter/models/short_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:grocery_flutter/components/ingredient_card.dart';
import 'package:grocery_flutter/models/category_model.dart';

class CategorySelectCard extends StatelessWidget {
  final WidgetRef ref;
  final CategoryModel category;
  final void Function(String id) onDecrement;
  final void Function(String id) onIncrement;
  final void Function(ShortItem newItem) onCreateItem;
  final void Function() onEditCategory;
  final void Function(ShortItem) onEditItem;

  const CategorySelectCard({
    super.key,
    required this.ref,
    required this.category,
    required this.onDecrement,
    required this.onIncrement,
    required this.onCreateItem,
    required this.onEditCategory,
    required this.onEditItem,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpansionTile(
            initiallyExpanded: true,
            title: GestureDetector(
              onTap: onEditCategory,
              child: Text(
                category.name,
                style: TextTheme.of(context).titleMedium,
              ),
            ),
            children: [
              for (var item in category.items)
                IngredientCard(
                  info: item,
                  onDecrement: () => onDecrement(item.id),
                  onIncrement: () => onIncrement(item.id),
                  onRemove: null,
                  onLongpress: () => onEditItem(item),
                ),
              IconButton(
                onPressed:
                    () => createItemDialog(
                      context,
                      ref,
                      category.id,
                      onCreateItem,
                    ),
                icon: const Row(
                  spacing: 10,
                  children: [Icon(Icons.add), Text("New item")],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
