import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/report_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/report_models.dart';
import '../../data/models/student.dart';
import '../../providers/report_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/person_tile.dart';
import '../../widgets/pressable.dart';

enum _Period { thisMonth, lastMonth, allTime }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _Period _period = _Period.thisMonth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() {
    final today = AppDates.today();
    final (from, to) = switch (_period) {
      _Period.thisMonth => (DateTime(today.year, today.month), today),
      _Period.lastMonth => (
        DateTime(today.year, today.month - 1),
        DateTime(today.year, today.month, 0),
      ),
      _Period.allTime => (DateTime(2000), today),
    };
    return context.read<ReportProvider>().load(
      from: AppDates.toApi(from),
      to: AppDates.toApi(to),
    );
  }

  void _select(_Period period) {
    setState(() => _period = period);
    _load();
  }

  String get _periodLabel => switch (_period) {
    _Period.thisMonth => ReportStrings.thisMonth.toLowerCase(),
    _Period.lastMonth => ReportStrings.lastMonth.toLowerCase(),
    _Period.allTime => ReportStrings.allTime.toLowerCase(),
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();
    final report = provider.report;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(ReportStrings.title)),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                0,
              ),
              children: [
                for (final (period, label) in [
                  (_Period.thisMonth, ReportStrings.thisMonth),
                  (_Period.lastMonth, ReportStrings.lastMonth),
                  (_Period.allTime, ReportStrings.allTime),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.sm,
                    ),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _period == period,
                      labelStyle: _period == period
                          ? TextStyle(color: scheme.onPrimary)
                          : null,
                      onSelected: (_) => _select(period),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody(
              isLoading: provider.isLoading,
              errorMessage: provider.errorMessage,
              hasData: report != null,
              onRetry: _load,
              builder: (_) => RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  children: [
                    _AttendanceCard(rows: report!.attendance),
                    const SizedBox(height: AppSpacing.md),
                    _NoGiftsCard(students: report.studentsWithoutGifts),
                    const SizedBox(height: AppSpacing.md),
                    _MetricCard(
                      icon: Icons.groups_rounded,
                      title: ReportStrings.classesAboveAverage,
                      subtitle: ReportStrings.averageLine(
                        report.classesAboveAverage.average,
                        [
                          for (final c in report.classesAboveAverage.classes)
                            c.name,
                        ],
                      ),
                      value: report.classesAboveAverage.classes.length,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _MetricCard(
                      icon: Icons.auto_stories_rounded,
                      title: ReportStrings.memorizationTitle(_periodLabel),
                      subtitle: ReportStrings.recordsAdded,
                      value: report.memorizationCount,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatefulWidget {
  const _AttendanceCard({required this.rows});

  final List<AttendanceSummary> rows;

  @override
  State<_AttendanceCard> createState() => _AttendanceCardState();
}

class _AttendanceCardState extends State<_AttendanceCard> {
  static const _preview = 5;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final rows = _all ? widget.rows : widget.rows.take(_preview).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ReportStrings.attendanceSummary,
                    style: textTheme.titleLarge?.copyWith(fontSize: 16),
                  ),
                ),
                if (widget.rows.length > _preview)
                  TextButton(
                    onPressed: () => setState(() => _all = !_all),
                    child: Text(
                      _all ? ReportStrings.showLess : ReportStrings.seeAll,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                _Legend(color: scheme.primary, label: ReportStrings.present),
                const SizedBox(width: 14),
                _Legend(color: tokens.warning, label: ReportStrings.late),
                const SizedBox(width: 14),
                _Legend(color: tokens.error, label: ReportStrings.absent),
                const Spacer(),
                Flexible(
                  child: Text(
                    ReportStrings.mostAbsences,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (widget.rows.isEmpty)
              Text(ReportStrings.noAttendance, style: textTheme.bodySmall)
            else
              for (final row in rows) ...[
                _StudentBar(row: row),
                const SizedBox(height: AppSpacing.md),
              ],
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _StudentBar extends StatelessWidget {
  const _StudentBar({required this.row});

  final AttendanceSummary row;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final parts = [
      (row.present, scheme.primary),
      (row.late, tokens.warning),
      (row.absent, tokens.error),
    ].where((p) => p.$1 > 0).toList();

    return Semantics(
      label:
          '${row.name}: ${row.present} ${ReportStrings.present}, '
          '${row.late} ${ReportStrings.late}, ${row.absent} ${ReportStrings.absent}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    row.name,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  ReportStrings.absentCount(row.absent),
                  style: textTheme.labelLarge?.copyWith(
                    color: tokens.error,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < parts.length; i++) ...[
                      if (i > 0) const SizedBox(width: 2),
                      Expanded(
                        flex: parts[i].$1,
                        child: ColoredBox(color: parts[i].$2),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoGiftsCard extends StatelessWidget {
  const _NoGiftsCard({required this.students});

  final List<StudentSummary> students;

  void _showList(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.7,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Text(
                  ReportStrings.studentsWithoutGifts,
                  style: Theme.of(sheet).textTheme.titleLarge,
                ),
              ),
              if (students.isEmpty)
                EmptyState(
                  icon: Icons.redeem_rounded,
                  message: ReportStrings.everyoneHasGift,
                ),
              for (final s in students)
                PersonTile(
                  initials: s.initials,
                  title: s.fullName,
                  subtitle: s.classroom?.name,
                  onTap: () {
                    Navigator.of(sheet).pop();
                    context.push(Routes.student(s.id));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Pressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showList(context),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                _IconTile(
                  icon: Icons.redeem_rounded,
                  bg: tokens.goldContainer,
                  fg: tokens.onGoldContainer,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ReportStrings.studentsWithoutGifts,
                        style: textTheme.titleMedium,
                      ),
                      Text(ReportStrings.tapToSee, style: textTheme.labelSmall),
                    ],
                  ),
                ),
                Container(
                  height: 28,
                  constraints: const BoxConstraints(minWidth: 28),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                  ),
                  alignment: AlignmentDirectional.center,
                  decoration: ShapeDecoration(
                    color: tokens.gold,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    '${students.length}',
                    style: textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF1F2937),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _IconTile(
              icon: icon,
              bg: scheme.primaryContainer,
              fg: scheme.onPrimaryContainer,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  Text(subtitle, style: textTheme.labelSmall),
                ],
              ),
            ),
            Text(
              '$value',
              style: textTheme.displaySmall?.copyWith(
                fontSize: 24,
                color: scheme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.bg, required this.fg});

  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
      ),
      child: Icon(icon, color: fg),
    );
  }
}
