import 'package:material_ui/material_ui.dart';

void editDialog(
  BuildContext context,
  Function(String)? onAccept,
  Function()? onDelete,
  Function()? onCancel,
  String title, {
  String acceptText = "Accept",
  String cancelText = "Cancel",
  String deleteText = "Delete",
  FormFieldValidator? validator,
}) {
  if (!context.mounted) return;
  showAdaptiveDialog(
    context: context,
    builder:
        (ctx) => StatefulBuilder(
          builder: (ctx, setstate) {
            final controller = TextEditingController();
            final focusNode = FocusNode();
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                child: Column(
                  spacing: 5,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                    TextField(controller: controller, focusNode: focusNode),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        FilledButton.tonal(
                          onPressed: onCancel,
                          child: Text(cancelText),
                        ),
                        FilledButton(
                          onPressed:
                              onAccept != null
                                  ? () => onAccept(controller.text)
                                  : null,
                          child: Text(acceptText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
  );
}
