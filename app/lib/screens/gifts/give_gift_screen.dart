import 'package:material_ui/material_ui.dart';

import '../../widgets/placeholder_view.dart';

class GiveGiftScreen extends StatelessWidget {
  const GiveGiftScreen({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderView(title: 'Give a gift');
}
