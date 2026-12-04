import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/show_error.dart';
import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:grocery_flutter/models/grocery_list_item_display.dart';
import 'package:grocery_flutter/models/short_item.dart';

class RequestItemPage extends ConsumerStatefulWidget {
  const RequestItemPage({super.key});

  @override
  ConsumerState<RequestItemPage> createState() => _RequestItemPageState();
}

class _RequestItemPageState extends ConsumerState<RequestItemPage> {
  final TextEditingController groupNameController = TextEditingController();

  GroceryListItemDisplay? selectedItem = null;
  String query = "";

  void submitRequestItem(BuildContext context, ShortItem item) async {
    var result = await requestItem(item);
    if (!context.mounted) return;
    switch (result) {
      case AsyncData():
        ref.invalidate(getRequestedItemsProvider);
        Navigator.of(context).pop();
      case AsyncError(:final error):
        showErrorMessage(context, error.toString(), "Failed to request item");
      default:
        throw Exception();
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchIngredientsResults = ref.watch(searchItemsProvider(query));
    return Scaffold(
      appBar: AppBar(title: Text('Request item')),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 20,
        children: <Widget>[
          switch (searchIngredientsResults) {
            AsyncData(:final value) when value.isEmpty => const Center(
              child: Text("No results for this query"),
            ),
            AsyncData(:final value) => Expanded(
              child: ListView.separated(
                itemCount: value.length,
                separatorBuilder: (_, _) => SizedBox.square(dimension: 5),
                itemBuilder: (context, index) {
                  var item = value[index];

                  return GestureDetector(
                    onTap: () {
                      if (context.mounted) {
                        print("Selected item: ${item.name}");
                        setState(() {
                          selectedItem = item;
                        });
                      }
                    },
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(item.name),
                      ),
                    ),
                  );
                },
              ),
            ),
            AsyncError(:final error) => ErrorWidget(error),
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
          },
          selectedItem == null
              ? SizedBox.shrink()
              : GestureDetector(
                onTap: () => setState(() => selectedItem = null),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(selectedItem!.name),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    icon: Icon(Icons.search),
                    hintText: "Search",
                  ),
                  onChanged: (val) => setState(() => query = val),
                ),
              ),
              IconButton(onPressed: null, icon: Icon(Icons.add)),
            ],
          ),
          FilledButton(
            onPressed:
                selectedItem == null
                    ? null
                    : () =>
                        submitRequestItem(context, selectedItem!.toShortItem()),
            child: Text('Request'),
          ),
        ],
      ),
    );
  }
}
