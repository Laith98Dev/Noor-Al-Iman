import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import 'empty_state.dart';

/// Temporary body for screens that are built in later tasks.
class PlaceholderView extends StatelessWidget {
  const PlaceholderView({
    super.key,
    required this.title,
    this.showAppBar = true,
  });

  final String title;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: Text(title)) : null,
      body: const EmptyState(
        icon: Icons.construction_rounded,
        message: AppStrings.comingSoon,
      ),
    );
  }
}
