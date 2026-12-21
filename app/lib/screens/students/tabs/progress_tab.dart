import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../widgets/empty_state.dart';

/// Filled in by a later task.
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: Icons.hourglass_empty_rounded,
    message: AppStrings.comingSoon,
  );
}
