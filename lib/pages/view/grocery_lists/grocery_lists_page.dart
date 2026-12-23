import 'dart:async';

import 'package:grocery_flutter/http/item/item_controller.dart';
import 'package:grocery_flutter/http/requests/request_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/helpers/time_delta.dart';
import 'package:grocery_flutter/http/grocery-list/grocery_list_controller.dart';
import 'package:grocery_flutter/pages/view/grocery_list_info/grocery_list_info_args.dart';
import 'package:grocery_flutter/components/grocery_list_card.dart';

class ViewGroceryListsPage extends ConsumerStatefulWidget {
  const ViewGroceryListsPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ViewGroceryListsPageState();
}

class _ViewGroceryListsPageState extends ConsumerState<ConsumerStatefulWidget> {
  bool updateScheduled = false;
  Timer? nextUpdateFuture;

  @override
  void dispose() {
    super.dispose();
    // dispose of timer update future
    nextUpdateFuture?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final lists = ref.watch(getAllListsProvider);
    if (!updateScheduled && lists.asData != null) {
      final list = lists.asData!.value.map(
        (x) => (DateTime.now().difference(x.createdTime).nextUpdate),
      );
      if (list.isNotEmpty) {
        Duration nextUpdate = list.first.nextUpdate;
        for (Duration item in list) {
          if (item < nextUpdate) nextUpdate = item;
        }
        print("Updating ${(-nextUpdate).description}");
        setState(() {
          if (!context.mounted) return;
          updateScheduled = true;
        });
        nextUpdateFuture = Timer(nextUpdate, () {
          setState(() => updateScheduled = false);
        });
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Grocery lists')),
      body: switch (lists) {
        AsyncData(:final value) =>
          value.isEmpty
              ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_cart, size: 70),
                    Text(
                      "You haven't made any grocery lists yet",
                      textScaler: TextScaler.linear(1.3),
                    ),
                  ],
                ),
              )
              : RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(getItemsInGroupProvider);
                  ref.invalidate(getRequestedItemsProvider);
                  return await ref.refresh(getAllListsProvider.future);
                },
                child: ListView(
                  padding: EdgeInsets.all(10),
                  children: <Widget>[
                    Wrap(
                      runSpacing: 10,
                      children:
                          value
                              .map(
                                (e) => GroceryListCard(
                                  info: e,
                                  onTap:
                                      () => Navigator.of(context).pushNamed(
                                        '/view-grocery-list',
                                        arguments: GroceryListInfoArgs(list: e),
                                      ),
                                ),
                              )
                              .toList(),
                    ),
                  ],
                ),
              ),
        AsyncError(:final error) => Center(child: Text(error.toString())),
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
      },
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.of(context).pushNamed('/create-list-redirect');
        },
      ),
    );
  }
}
