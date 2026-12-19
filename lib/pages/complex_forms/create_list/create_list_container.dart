import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/helpers/iterator.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/recipe/recipe_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:grocery_flutter/models/category_model.dart';
import 'package:grocery_flutter/models/full_recipe_model.dart';
import 'package:grocery_flutter/models/short_item.dart';
import 'package:grocery_flutter/pages/complex_forms/create_list/create_list_args.dart';

class CreateListContainer extends ConsumerWidget {
  const CreateListContainer({super.key});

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
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Navigator.of(context).popAndPushNamed(
          '/create-list',
          arguments: CreateListArgs(
            items.value!,
            requests.value!,
            recipes.value!,
          ),
        ),
      );
      return const Center(child: CircularProgressIndicator());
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
