import 'package:material_ui/material_ui.dart';

class SocialTabIcon extends StatelessWidget {
  const SocialTabIcon({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.person),
    onPressed: () => Navigator.of(context).pushNamed('/social'),
  );
}
