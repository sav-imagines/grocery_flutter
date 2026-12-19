import 'package:badges/badges.dart' as badges;
import 'package:material_ui/material_ui.dart';
import 'package:grocery_flutter/helpers/time_delta.dart';
import 'package:grocery_flutter/models/grocery_list_display.dart';

class GroceryListCard extends StatelessWidget {
  final GroceryListDisplay info;
  final void Function()? onTap;

  const GroceryListCard({super.key, required this.info, required this.onTap});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: ShapeDecoration(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(11)),
          ),
          color: theme.buttonTheme.colorScheme!.secondaryContainer,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            badges.Badge(
              position: badges.BadgePosition.bottomEnd(bottom: -9, end: -7),
              badgeStyle: badges.BadgeStyle(
                badgeColor: theme.colorScheme.onPrimaryContainer,
              ),
              badgeContent: Text(
                info.itemsCount.toString(),
                style: TextStyle(
                  color: theme.colorScheme.surface,
                  fontSize: 20,
                ),
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 64,
                // color: Theme.of(context).colorScheme.onInverseSurface,
              ),
            ),
            SizedBox.square(dimension: 12),
            Text(DateTime.now().difference(info.createdTime).description),
          ],
        ),
      ),
    );
  }
}
