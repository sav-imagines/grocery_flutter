import 'dart:convert';

import 'package:grocery_flutter/http/grocery-list/grocery_list_controller.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/state/global_state.dart';
import 'package:http/http.dart' as http;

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
