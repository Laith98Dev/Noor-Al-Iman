import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import 'pressable.dart';

enum AppButtonVariant { primary, outlined, danger, outlinedDanger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final onTap = isLoading ? null : onPressed;
    final child = isLoading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    return Pressable(
      enabled: onTap != null,
      child: SizedBox(
        height: height,
        child: switch (variant) {
          AppButtonVariant.outlined => OutlinedButton(
            onPressed: onTap,
            child: child,
          ),
          AppButtonVariant.outlinedDanger => OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              side: BorderSide(color: Theme.of(context).colorScheme.error),
            ),
            onPressed: onTap,
            child: child,
          ),
          AppButtonVariant.danger => FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: onTap,
            child: child,
          ),
          AppButtonVariant.primary => FilledButton(
            onPressed: onTap,
            child: child,
          ),
        },
      ),
    );
  }
}
