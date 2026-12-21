import 'package:material_ui/material_ui.dart';

import '../../widgets/placeholder_view.dart';

class StudentFormScreen extends StatelessWidget {
  const StudentFormScreen({super.key, this.studentId});

  final int? studentId;

  @override
  Widget build(BuildContext context) => const PlaceholderView(title: 'Student');
}
