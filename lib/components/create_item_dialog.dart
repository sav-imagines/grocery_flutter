import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/show_error.dart';
import 'package:grocery_flutter/http/grocery-list/grocery_list_controller.dart';
import 'package:grocery_flutter/http/item/create_item_model.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/models/short_item.dart';
import 'package:material_ui/material_ui.dart';

void createItemDialog(
  BuildContext context,
  WidgetRef ref,
  String categoryId,
  void Function(ShortItem) setItem,
) {
  final controller = TextEditingController();

  void onAccept() async {
    final result = await createItem(
      CreateItemModel(categoryId: categoryId, name: controller.text),
    );
    if (!context.mounted) return;
    if (!result.isSuccess) {
      showError(context, (result as RequestError));
      return;
    } else {
      ref.invalidate(getItemsInGroupProvider);
      ref.invalidate(getRequestedItemsProvider);
      ref.invalidate(getAllListsProvider);
      setItem(
        ShortItem(id: (result as RequestSuccess).result, name: controller.text),
      );
    }
    Navigator.of(context).pop();
  }

  if (!context.mounted) return;
  showAdaptiveDialog(
    context: context,
    builder:
        (ctx) => StatefulBuilder(
          builder: (ctx, setstate) {
            final focusNode = FocusNode();
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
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
                    TextField(controller: controller, focusNode: focusNode),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        FilledButton.tonal(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text("Cancel"),
                        ),
                        FilledButton(
                          onPressed: onAccept,
                          child: Text("Create"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
  );
}
