import 'package:material_ui/material_ui.dart';

class WaitingMessageComponent extends StatelessWidget {
  final String message;

  const WaitingMessageComponent(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(11)),
        ),
      ),
      child: Column(
        spacing: 12,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [Center(child: CircularProgressIndicator()), Text(message)],
      ),
    );
  }
}
