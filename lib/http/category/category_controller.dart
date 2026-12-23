import 'package:grocery_flutter/http/auth/auth_controller.dart';
import 'package:grocery_flutter/http/category/short_category.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/models/category_model.dart';
import 'package:grocery_flutter/state/global_state.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'category_controller.g.dart';

const String baseUrl = AuthController.baseUrl;

Future<RequestResult<String>> createCategory(String categoryName) async {
  try {
    final uri = Uri.parse("$baseUrl/api/category");
    final response = await http.post(
      uri,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwt",
      },
      body: '"$categoryName"',
    );
    return switch (response.statusCode) {
      200 => RequestSuccess(response.body),
      _ => RequestResponseError(response),
    };
  } catch (error) {
    return RequestConnectionError(error as Exception);
  }
}

Future<RequestResult<void>> deleteCategory(String categoryId) async {
  try {
    final uri = Uri.parse("$baseUrl/api/category?id=$categoryId");
    final response = await http.delete(
      uri,
      headers: {"Authorization": "Bearer $jwt"},
    );
    return RequestResult.empty(response);
  } catch (error) {
    return RequestConnectionError(error as Exception);
  }
}

Future<RequestResult<void>> renameCategory(
  String categoryId,
  String newName,
) async {
  try {
    final uri = Uri.parse("$baseUrl/api/category/rename");
    final json = '{"id": "$categoryId", "name": "$newName"}';
    final response = await http.patch(
      uri,
      headers: {
        "Authorization": "Bearer $jwt",
        "Content-Type": "application/json",
      },
      body: json,
    );
    return RequestResult.empty(response);
  } catch (error) {
    if (error is Exception) {
      return RequestConnectionError(error);
    } else {
      return RequestError(error.toString());
    }
  }
}

// uses the getItemsInGroupProvider to fetch categories
// since that will have been fetched, it saves bandwidth
// selecting the parts we need prevents rerenders if only items in category change
@riverpod
Future<Iterable<ShortCategory>> getCategories(Ref ref) async => await ref.watch(
  getItemsInGroupProvider.selectAsync<Iterable<ShortCategory>>(
    (List<CategoryModel> l) =>
        l.map<ShortCategory>((CategoryModel c) => ShortCategory(c.id, c.name)),
  ),
);
