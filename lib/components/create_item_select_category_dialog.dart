import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/error_message_component.dart';
import 'package:grocery_flutter/components/show_error.dart';
import 'package:grocery_flutter/http/category/category_controller.dart';
import 'package:grocery_flutter/http/category/short_category.dart';
import 'package:grocery_flutter/http/grocery-list/grocery_list_controller.dart';
import 'package:grocery_flutter/http/item/create_item_model.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/models/short_item.dart';
import 'package:material_ui/material_ui.dart';

class CreateItemSelectCategoryDialog extends ConsumerStatefulWidget {
  final void Function(ShortItem) onCreateItem;

  const CreateItemSelectCategoryDialog(this.onCreateItem, {super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      CreateItemSelectCategoryDialogState();
}

class CreateItemSelectCategoryDialogState
    extends ConsumerState<CreateItemSelectCategoryDialog> {
  ShortCategory? selectedCategory = null;

  final controller = TextEditingController();

  void onAccept(String categoryId) async {
    print(categoryId);
    final result = await createItem(
      CreateItemModel(categoryId: categoryId, name: controller.text),
    );
    if (!mounted) return;
    if (!result.isSuccess) {
      showError(context, (result as RequestError));
      return;
    } else {
      ref.invalidate(getItemsInGroupProvider);
      ref.invalidate(getRequestedItemsProvider);
      ref.invalidate(getAllListsProvider);
      widget.onCreateItem(
        ShortItem(id: (result as RequestSuccess).result, name: controller.text),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final focusNode = FocusNode();
    final categories = ref.watch(getCategoriesProvider);
    switch (categories) {
      case AsyncData(:final value):
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Column(
              spacing: 5,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Create item",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                DropdownMenu(
                  onSelected:
                      (c) => setState(() {
                        selectedCategory = c;
                      }),
                  dropdownMenuEntries:
                      value
                          .map(
                            (x) => DropdownMenuEntry<ShortCategory>(
                              value: x,
                              label: x.name,
                            ),
                          )
                          .toList(),
                ),
                TextField(controller: controller, focusNode: focusNode),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    FilledButton.tonal(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text("Cancel"),
                    ),
                    FilledButton(
                      onPressed:
                          selectedCategory == null
                              ? null
                              : () => onAccept(selectedCategory!.id),
                      child: Text("Create"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      case AsyncError(:final error):
        return ErrorMessageComponent(message: error.toString());
      case AsyncLoading():
        return const CircularProgressIndicator();
    }
  }
}
