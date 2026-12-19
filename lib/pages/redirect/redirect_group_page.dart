import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_flutter/components/waiting_message_component.dart';
import 'package:grocery_flutter/http/social/social_controller.dart';

class RedirectGroupPage extends ConsumerWidget {
  const RedirectGroupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userInfo = ref.watch(getMyInfoProvider);

    ref.listen(getMyInfoProvider, (_, next) {
      next.whenData((userInfo) {
        if (userInfo.isInGroup) {
          Navigator.of(context).popAndPushNamed('/home');
        } else {
          Navigator.of(context).popAndPushNamed('/received-invites');
        }
      });
    });

    return Scaffold(
      body: switch (userInfo) {
        AsyncData() => const Center(child: Text("Redirecting.")),
        AsyncError(:final error) => ErrorWidget(error),
        AsyncLoading() => const WaitingMessageComponent(
          "Fetching group info...",
        ),
      },
    );
  }
}
