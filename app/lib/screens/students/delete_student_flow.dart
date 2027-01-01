import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/student_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/confirm_dialog.dart';

/// Delete with the S018 fallback: a student with attendance can only be marked inactive.
Future<void> deleteStudentFlow(BuildContext context, int studentId) async {
  final provider = context.read<StudentProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);

  final confirmed = await ConfirmDialog.show(
    context,
    title: StudentStrings.deleteTitle,
    message: StudentStrings.deleteMessage,
    confirmLabel: StudentStrings.delete,
    danger: true,
  );
  if (!confirmed) return;

  final outcome = await provider.delete(studentId);
  switch (outcome) {
    case DeleteOutcome.deleted:
      messenger.showSnackBar(
        const SnackBar(content: Text(StudentStrings.deleted)),
      );
      router.pop();
    case DeleteOutcome.hasAttendance:
      if (!context.mounted) return;
      final markInactive = await showDialog<bool>(
        context: context,
        builder: (_) => const CannotDeleteDialog(),
      );
      if (markInactive == true && await provider.setActive(studentId, false)) {
        messenger.showSnackBar(
          const SnackBar(content: Text(StudentStrings.markedInactive)),
        );
      }
    case DeleteOutcome.failed:
      messenger.showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? AppStrings.somethingWrong),
        ),
      );
  }
}

/// S018 Delete Check Dialog.
class CannotDeleteDialog extends StatelessWidget {
  const CannotDeleteDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Dialog(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: context.tokens.errorContainer,
              child: Icon(Icons.block_rounded, color: context.tokens.error),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(StudentStrings.cannotDeleteTitle, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Text(
              StudentStrings.cannotDeleteMessage,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg + AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppStrings.cancel,
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    label: StudentStrings.markInactive,
                    icon: Icons.person_off_outlined,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
