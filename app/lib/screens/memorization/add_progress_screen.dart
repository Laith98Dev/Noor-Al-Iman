import 'package:material_ui/material_ui.dart';

import '../../widgets/placeholder_view.dart';

class AddProgressScreen extends StatelessWidget {
  const AddProgressScreen({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderView(title: 'Add progress');
}
