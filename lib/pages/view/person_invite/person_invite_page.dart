import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:grocery_flutter/helpers/time_delta.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/http/social/social_controller.dart';
import 'package:grocery_flutter/http/social/user_info.dart';
import 'package:grocery_flutter/pages/view/person_invite/person_invite_args.dart';

class PersonInvitePage extends ConsumerStatefulWidget {
  const PersonInvitePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PersonInvitePageState();
}

class _PersonInvitePageState extends ConsumerState<PersonInvitePage> {
  bool wasInvited = false;

  void invitePerson(BuildContext context, UserInfo person) async {
    var result = await inviteUser(person.id);
    if (!context.mounted) return;
    if (result is RequestSuccess) {
      ref.invalidate(isInvitedProvider(person.id));
      ref.invalidate(getSentInvitesProvider);
      ref.invalidate(getUsersByNameProvider);
      Navigator.of(context).pop();
      Navigator.of(context).pop();
    } else if (result is RequestError) {
      Fluttertoast.showToast(msg: result.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as PersonInviteArgs;
    final person = args.person;
    final isInvited = ref.watch(isInvitedProvider(person.id));

    return Scaffold(
      appBar: AppBar(title: const Text("View user")),
      body: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Icon(Icons.person, size: 100),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    person.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      'Joined ${DateTime.now().difference(person.joinedAt).description}',
                    ),
                  ),
                ],
              ),
            ],
          ),
          switch (person) {
            UserInfo(:final isInGroup) when isInGroup => FilledButton(
              onPressed: null,
              child: Text("Person is already in a group."),
            ),
            UserInfo() => switch (isInvited) {
              AsyncData(:final value) when value && wasInvited => FilledButton(
                onPressed: null,
                style: Theme.of(context).filledButtonTheme.style,
                child: const Text("Person was invited"),
              ),
              AsyncData() => FilledButton(
                onPressed: () async => invitePerson(context, person),
                child: const Text("Invite"),
              ),
              AsyncError(:final error) => ErrorWidget(error),
              AsyncLoading() => CircularProgressIndicator(),
            },
          },
        ],
      ),
    );
  }
}
