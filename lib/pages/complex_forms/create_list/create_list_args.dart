import 'package:grocery_flutter/models/category_model.dart';
import 'package:grocery_flutter/models/full_recipe_model.dart';
import 'package:grocery_flutter/models/short_item.dart';

class CreateListArgs {
  final List<CategoryModel> items;
  final List<ShortItem> requests;
  final List<FullRecipeModel> recipes;
  CreateListArgs(this.items, this.requests, this.recipes);
}
