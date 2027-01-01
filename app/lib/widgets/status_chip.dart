import 'package:material_ui/material_ui.dart';

import '../core/constants/attendance_strings.dart';
import '../core/l10n/data_labels.dart';
import '../core/theme/app_theme.dart';

/// Attendance status pill: 24 tall, tinted background, never colour only.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.short = false});

  final String? status;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = switch (status) {
      'Present' => (t.successContainer, t.success),
      'Absent' => (t.errorContainer, t.error),
      'Late' => (t.warningContainer, t.warningText),
      _ => (t.surface2, Theme.of(context).colorScheme.onSurfaceVariant),
    };
    final text = switch (status) {
      null => '-',
      'Present' when short => AttendanceStrings.presentShort,
      'Absent' when short => AttendanceStrings.absentShort,
      'Late' when short => AttendanceStrings.lateShort,
      final s => DataLabels.status(s),
    };
    return Container(
      height: 24,
      constraints: const BoxConstraints(minWidth: 32),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      alignment: AlignmentDirectional.center,
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
