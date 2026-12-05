import 'package:flutter/material.dart';
import 'package:grocery_flutter/components/show_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/helpers/iterator.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/recipe/recipe_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/models/category_model.dart';
import 'package:grocery_flutter/models/full_recipe_model.dart';
import 'package:grocery_flutter/models/short_item.dart';
import 'package:grocery_flutter/pages/complex_forms/create_list/create_list_page.dart';
import 'package:grocery_flutter/http/grocery-list/grocery_list_controller.dart';

class CreateListContainer extends ConsumerWidget {
  const CreateListContainer({super.key});

  void saveList(
    BuildContext context,
    WidgetRef ref,
    List<CategoryModel> items,
  ) async {
    var result = await createList(items);
    if (!context.mounted) return;
    if (result.isSuccess) {
      // delete all requests, since we've made a list
      final requestsResult = await deleteAllRequests();
      if (!context.mounted) return;
      if (requestsResult.isSuccess) {
        ref.invalidate(getAllListsProvider);
        Navigator.of(context).pop();
      } else {
        showError(context, requestsResult as RequestError);
      }
    } else if (result is RequestError) {
      showError(context, result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<CategoryModel>> items = ref.watch(
      getItemsInGroupProvider,
    );
    final AsyncValue<List<ShortItem>> requests = ref.watch(
      getRequestedItemsProvider,
    );
    final AsyncValue<List<FullRecipeModel>> recipes = ref.watch(
      getFullRecipeModelsProvider,
    );
    final waiters = [items, requests, recipes];
    if (waiters.all((x) => x.hasValue)) {
      return CreateListPage(
        categories: items.value!,
        requests: requests.value!,
        recipes: recipes.value!,
        saveList: (ctx, items) => saveList(ctx, ref, items),
      );
    } else if (waiters.any((x) => x.isLoading)) {
      return const Center(child: CircularProgressIndicator());
    } else {
      for (Object error in waiters
          .where((x) => x.hasError)
          .map((x) => x.error!)) {
        return ErrorWidget(Exception(error));
      }
      return ErrorWidget("Programming error.");
    }
  }
}
