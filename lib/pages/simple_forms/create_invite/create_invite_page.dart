import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/http/social/request_result.dart';
import 'package:grocery_flutter/http/social/social_controller.dart';
import 'package:grocery_flutter/http/social/user_info.dart';
import 'package:grocery_flutter/pages/view/person_invite/person_invite_args.dart';
import 'package:grocery_flutter/components/person_card.dart';

class CreateInvitePage extends ConsumerStatefulWidget {
  const CreateInvitePage({super.key});

  @override
  ConsumerState<CreateInvitePage> createState() => _CreateInvitePageState();
}

class _CreateInvitePageState extends ConsumerState<CreateInvitePage> {
  // will NOT work if not initialized to null
  List<UserInfo>? foundUsers = null;
  final searchController = TextEditingController();
  String query = "";

  @override
  Widget build(BuildContext context) {
    final foundUsers = ref.watch(getUsersByNameProvider(query));

    return Scaffold(
      appBar: AppBar(title: const Text('Invite user')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          switch (foundUsers) {
            AsyncData(:final value) when value.isEmpty => const Center(
              child: Text("No users were found with that query."),
            ),
            AsyncData(:final value) => Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: value.length,
                itemBuilder:
                    (ctx, i) => GestureDetector(
                      onTap:
                          () => Navigator.of(context).pushNamed(
                            '/invite-person',
                            arguments: PersonInviteArgs(person: value[i]),
                          ),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(value[i].name),
                        ),
                      ),
                    ),
              ),
            ),
            AsyncError(:final error) => ErrorWidget(error),
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
          },
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              label: const Text('Search'),
              hintText: 'username',
              prefixIcon: Icon(Icons.search),
            ),
            controller: searchController,
            onChanged: (value) => setState(() => query = value),
            canRequestFocus: true,
          ),
        ],
      ),
    );
  }
}
