import 'package:grocery_flutter/http/category/category_controller.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:grocery_flutter/components/edit_dialog.dart';
import 'package:grocery_flutter/components/show_confirmation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/category_select_card.dart';
import 'package:grocery_flutter/components/recipe_select_card.dart';
import 'package:grocery_flutter/components/show_error.dart';
import 'package:grocery_flutter/helpers/clamp.dart';
import 'package:grocery_flutter/http/grocery-list/grocery_list_controller.dart';
import 'package:grocery_flutter/http/recipe/recipe_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/models/category_model.dart';
import 'package:grocery_flutter/models/full_recipe_model.dart';
import 'package:grocery_flutter/models/short_item.dart';
import 'package:grocery_flutter/pages/complex_forms/create_list/create_list_args.dart';

class CreateListPage extends ConsumerStatefulWidget {
  const CreateListPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CreateListPageState();
}

class _CreateListPageState extends ConsumerState<CreateListPage> {
  bool initFinished = false;
  late List<CategoryModel> items;
  late List<ShortItem> requests;
  late List<FullRecipeModel> recipes;

  Function() pop(BuildContext context) => () => Navigator.of(context).pop();

  void saveList(BuildContext context, WidgetRef ref) async {
    var result = await createList(items);
    if (!context.mounted) return;
    if (result.isSuccess) {
      // delete all requests, since we've made a list
      final requestsResult = await deleteAllRequests();
      if (!context.mounted) return;
      if (requestsResult.isSuccess) {
        ref.invalidate(getAllListsProvider);
        ref.invalidate(getRequestedItemsProvider);
        ref.invalidate(getFullRecipeModelsProvider);
        Navigator.of(context).pop();
      } else {
        showError(context, requestsResult as RequestError);
      }
    } else if (result is RequestError) {
      showError(context, result);
    }
  }

  void updateItemQuantity(String id, int delta) {
    ShortItem? foundItem = null;

    for (CategoryModel cat in items) {
      for (ShortItem item in cat.items) {
        if (item.id == id) {
          foundItem = item;
          break;
        }
      }
      if (foundItem != null) break;
    }

    if (!mounted) return;
    if (foundItem != null) {
      setState(
        () => foundItem!.quantity = clamp(foundItem.quantity + delta, 0, 99),
      );
    } else
      showErrorMessage(
        context,
        "Did not find an item of id $id",
        "Missing item",
      );
  }

  void updateRecipeQuantity(int recipeIdx, int delta) {
    final recipe = recipes[recipeIdx];
    if (mounted)
      setState(() {
        recipe.quantity = clamp(recipe.quantity + delta, 0, 99);
      });
    for (ShortItem item in recipe.items ?? []) {
      updateItemQuantity(item.id, delta);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as CreateListArgs;
    if (!initFinished) {
      items = args.items;
      recipes = args.recipes;
      requests = args.requests;

      for (ShortItem item in requests) {
        updateItemQuantity(item.id, item.quantity);
      }
      setState(() {
        initFinished = true;
      });
    }
    return Scaffold(
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 12,
        children: [
          FloatingActionButton(
            onPressed: () => saveList(context, ref),
            child: Icon(Icons.save),
          ),
          FloatingActionButton.extended(
            label: const Text("New category"),
            onPressed: () {
              Navigator.of(context).pushNamed(
                '/create-category',
                arguments: CreateListArgs(items, requests, recipes),
              );
            },
            icon: const Icon(Icons.add),
            heroTag: null,
          ),
        ],
      ),
      appBar: AppBar(title: const Text("New grocery list")),
      body: ListView(
        children: [
          RecipeSelectCard(
            recipes: recipes,
            onDecrement: (id) => updateRecipeQuantity(id, -1),
            onIncrement: (id) => updateRecipeQuantity(id, 1),
          ),
          for (CategoryModel category in items)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategorySelectCard(
                  ref: ref,
                  category: category,
                  onIncrement: (id) {
                    updateItemQuantity(id, 1);
                  },
                  onDecrement: (id) {
                    updateItemQuantity(id, -1);
                  },
                  onCreateItem: (ShortItem item) {
                    if (!mounted) return;
                    setState(() {
                      category.items.add(item);
                    });
                  },
                  onEditCategory:
                      () => editDialog(
                        context,
                        (String newName) async {
                          if (newName != category.name && newName.isNotEmpty) {
                            final result = await renameCategory(
                              category.id,
                              newName,
                            );
                            if (!context.mounted) return;
                            if (!result.isSuccess) {
                              showError(context, (result as RequestError));
                              return;
                            } else {
                              ref.invalidate(getItemsInGroupProvider);
                              ref.invalidate(getRequestedItemsProvider);
                              ref.invalidate(getAllListsProvider);
                              setState(() {
                                category.name = newName;
                              });
                              Navigator.of(context).pop();
                            }
                          }
                        },
                        () => showConfirmation(
                          context,
                          () async {
                            final result = await deleteCategory(category.id);
                            if (!context.mounted) return;
                            if (!result.isSuccess) {
                              showError(context, (result as RequestError));
                              return;
                            }
                            setState(() => items.remove(category));
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                          pop(context),
                          "Delete category '${category.name}' and all its items?",
                        ),
                        pop(context),
                        "Category '${category.name}'",
                      ),
                  onEditItem:
                      (ShortItem item) => editDialog(
                        context,
                        (String newName) async {
                          if (newName != item.name && newName.isNotEmpty) {
                            final result = await renameItem(item.id, newName);
                            if (!context.mounted) return;
                            if (!result.isSuccess) {
                              showError(context, (result as RequestError));
                              return;
                            } else {
                              ref.invalidate(getItemsInGroupProvider);
                              ref.invalidate(getRequestedItemsProvider);
                              ref.invalidate(getAllListsProvider);
                              setState(() {
                                item.name = newName;
                              });
                              Navigator.of(context).pop();
                            }
                          }
                        },
                        () => showConfirmation(
                          context,
                          () async {
                            final result = await deleteItem(item.id);
                            if (!context.mounted) return;
                            if (!result.isSuccess) {
                              showError(context, (result as RequestError));
                              return;
                            }
                            setState(() => category.items.remove(item));
                            ref.invalidate(getItemsInGroupProvider);
                            ref.invalidate(getRequestedItemsProvider);
                            ref.invalidate(getAllListsProvider);
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                          pop(context),
                          "Delete '${item.name}'?",
                        ),
                        pop(context),
                        "Item '${item.name}'",
                      ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
