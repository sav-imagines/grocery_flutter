import 'package:material_ui/material_ui.dart';
import 'package:grocery_flutter/components/item_card.dart';
import 'package:grocery_flutter/models/grocery_list_item_display.dart';

class CategoryView extends StatelessWidget {
  final MapEntry<String, List<GroceryListItemDisplay>> items;

  const CategoryView({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children:
            <Widget>[
                  Text(
                    style: Theme.of(context).textTheme.titleMedium,
                    items.key,
                  ),
                ]
                .followedBy(
                  items.value.map(
                    (element) => Row(
                      spacing: 7,
                      // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(element.quantity.toString()),
                        Text(element.name),
                      ],
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }
}
