import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/dashboard_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../data/models/classroom.dart';
import '../../data/models/student.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/person_tile.dart';
import '../../widgets/pressable.dart';

class SupervisorDashboardScreen extends StatefulWidget {
  const SupervisorDashboardScreen({super.key});

  @override
  State<SupervisorDashboardScreen> createState() =>
      _SupervisorDashboardScreenState();
}

class _SupervisorDashboardScreenState extends State<SupervisorDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() =>
      context.read<DashboardProvider>().load(UserRole.supervisor);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final user = context.watch<AuthProvider>().user!;
    final data = provider.supervisorDashboard;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(DashboardStrings.supervision),
        actions: [
          IconButton(
            onPressed: () => context.go(Routes.profile),
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: context.tokens.gold,
              child: Text(
                user.initials,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: AsyncBody(
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        hasData: data != null,
        onRetry: _load,
        builder: (_) => RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            children: [
              Text(
                DashboardStrings.greeting,
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(user.firstName, style: textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 36,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        DashboardStrings.myClassrooms,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      DashboardStrings.lastSevenDays,
                      style: textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (data!.classrooms.isEmpty)
                EmptyState(
                  icon: Icons.school_outlined,
                  message: DashboardStrings.noClassrooms,
                )
              else
                for (final room in data.classrooms) ...[
                  _ClassCard(room: room),
                  const SizedBox(height: AppSpacing.md),
                ],
              if (data.needsAttention.isNotEmpty)
                _AttentionCard(students: data.needsAttention),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.room});

  final Classroom room;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final rate = room.attendanceRateWeek;
    return Pressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.classroom(room.id)),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DashboardStrings.className(room.name),
                        style: textTheme.titleLarge,
                      ),
                    ),
                    Container(
                      height: 24,
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 10,
                      ),
                      alignment: AlignmentDirectional.center,
                      decoration: ShapeDecoration(
                        color: scheme.primaryContainer,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        DashboardStrings.studentsCount(room.enrolledCount),
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  DashboardStrings.teacherAndCurriculum(
                    room.teacher.name,
                    DataLabels.curriculum(room.curriculum.name),
                  ),
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DashboardStrings.attendanceThisWeek,
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      rate == null ? '-' : '${(rate * 100).round()}%',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: rate ?? 0,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.students});

  final List<StudentSummary> students;

  void _showList(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
              ),
              child: Text(
                DashboardStrings.needsAttention,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final s in students)
              PersonTile(
                initials: s.initials,
                title: s.fullName,
                subtitle: [
                  if (s.classroom != null) s.classroom!.name,
                  DashboardStrings.absences(s.absencesMonth ?? 0),
                ].join(' · '),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(Routes.student(s.id));
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final color = tokens.onGoldContainer;
    return Pressable(
      child: Material(
        color: tokens.goldContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(color: tokens.gold, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showList(context),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tokens.gold,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                  ),
                  child: const Icon(
                    Icons.priority_high_rounded,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DashboardStrings.needsAttentionCaps,
                        style: textTheme.labelSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.44,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DashboardStrings.absentStudents(students.length),
                        style: textTheme.titleMedium?.copyWith(color: color),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DashboardStrings.tapToSee,
                        style: textTheme.labelSmall?.copyWith(color: color),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
