import 'package:material_ui/material_ui.dart';

import 'error_view.dart';
import 'loading_view.dart';

/// Shows loading, error with retry, or the content, the same way on every screen.
class AsyncBody extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.builder,
    this.hasData = false,
  });

  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final WidgetBuilder builder;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    if (isLoading && !hasData) return const LoadingView();
    if (errorMessage != null && !hasData) {
      return ErrorView(message: errorMessage!, onRetry: onRetry);
    }
    return builder(context);
  }
}
