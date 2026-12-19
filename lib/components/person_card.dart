import 'package:material_ui/material_ui.dart';
import 'package:grocery_flutter/helpers/time_delta.dart';
import 'package:grocery_flutter/http/social/user_info.dart';

class PersonCard extends StatelessWidget {
  final UserInfo userInfo;
  final GestureTapCallback onTap;
  final bool isOwner;
  const PersonCard({
    super.key,
    required this.userInfo,
    required this.onTap,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(11)),
          ),
          color: Theme.of(context).buttonTheme.colorScheme!.onSecondary,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Icon(
              (isOwner || !userInfo.isInGroup
                  ? Icons.person
                  : Icons.person_outline),
              size: 100,
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              // mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  userInfo.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    'Joined ${DateTime.now().difference(userInfo.joinedAt).description}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
