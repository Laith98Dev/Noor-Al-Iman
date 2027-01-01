import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/history_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/attendance_record.dart';
import '../../../providers/student_history_provider.dart';
import '../../../widgets/async_body.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/status_chip.dart';

class AttendanceTab extends StatefulWidget {
  const AttendanceTab({super.key, required this.studentId});

  final int studentId;

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() =>
      context.read<StudentHistoryProvider>().load(widget.studentId);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentHistoryProvider>();
    final mine = provider.studentId == widget.studentId;
    final records = mine ? provider.attendance : const <AttendanceRecord>[];

    return AsyncBody(
      isLoading: provider.isLoading || !mine,
      errorMessage: provider.errorMessage,
      hasData: records.isNotEmpty,
      onRetry: _load,
      builder: (_) => records.isEmpty
          ? const EmptyState(
              icon: Icons.event_available_outlined,
              message: HistoryStrings.noAttendance,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                children: [
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < records.length; i++) ...[
                          if (i > 0) const Divider(),
                          _AttendanceRow(record: records[i]),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 10,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tokens.surface2,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
              ),
              child: Icon(Icons.calendar_today_outlined, color: muted),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppDates.dayFromApi(record.date),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (record.notes != null && record.notes!.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          size: 16,
                          color: tokens.warningText,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            record.notes!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: tokens.warningText,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            StatusChip(status: record.status),
          ],
        ),
      ),
    );
  }
}
