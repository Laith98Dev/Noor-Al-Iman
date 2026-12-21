import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import 'empty_state.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: message == AppStrings.noConnection
          ? Icons.wifi_off_rounded
          : Icons.error_outline_rounded,
      message: message,
      actionLabel: onRetry == null ? null : AppStrings.retry,
      onAction: onRetry,
      isError: message != AppStrings.noConnection,
    );
  }
}
