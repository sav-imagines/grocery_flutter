import 'package:material_ui/material_ui.dart';

void showConfirmation(
  BuildContext context,
  Function()? onAccept,
  Function()? onCancel,
  String title, {
  String acceptText = "Accept",
  String cancelText = "Cancel",
  String? query = null,
}) {
  if (!context.mounted) return;
  showDialog(
    context: context,
    builder:
        (BuildContext ctx) => AlertDialog(
          content: Text(title, style: Theme.of(context).textTheme.titleMedium),
          actions: [
            FilledButton.tonal(onPressed: onCancel, child: Text(cancelText)),
            FilledButton(onPressed: onAccept, child: Text(acceptText)),
          ],
          actionsAlignment: MainAxisAlignment.spaceEvenly,
        ),
  );
}

void cancelAction(BuildContext context) {
  Navigator.of(context).pop();
}
