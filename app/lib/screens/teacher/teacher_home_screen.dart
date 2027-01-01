import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/dashboard_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/app_user.dart';
import '../../data/models/classroom.dart';
import '../../data/models/student.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/geo_pattern.dart';
import '../../widgets/person_tile.dart';
import '../../widgets/status_chip.dart';

class TeacherHomeScreen extends StatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  static const _preview = 6;
  int? _classroomId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final students = context.read<StudentProvider>();
    await context.read<DashboardProvider>().load(UserRole.teacher);
    await students.loadAll();
  }

  /// Opens the Students tab filtered to the classroom shown here.
  void _openStudents(int classroomId) {
    context.read<StudentProvider>().showClassroom(classroomId);
    context.go(Routes.students);
  }

  Future<void> _takeAttendance(int classroomId) async {
    await context.push(Routes.attendance(classroomId));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final students = context.watch<StudentProvider>().all;
    final user = context.watch<AuthProvider>().user!;
    final data = dashboard.teacherDashboard;
    final rooms = data?.classrooms ?? const <Classroom>[];
    final room = rooms.isEmpty
        ? null
        : rooms.firstWhere(
            (r) => r.id == _classroomId,
            orElse: () => rooms.first,
          );
    final roomStudents = room == null
        ? const <StudentSummary>[]
        : students.where((s) => s.classroom?.id == room.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(DashboardStrings.myClassroom),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
            child: _GoldAvatar(initials: user.initials),
          ),
        ],
      ),
      body: AsyncBody(
        isLoading: dashboard.isLoading,
        errorMessage: dashboard.errorMessage,
        hasData: data != null,
        onRetry: _load,
        builder: (_) => RefreshIndicator(
          onRefresh: _load,
          child: room == null
              ? ListView(
                  children: [
                    SizedBox(height: AppSpacing.xxl),
                    EmptyState(
                      icon: Icons.school_outlined,
                      message: DashboardStrings.noClassrooms,
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  children: [
                    if (rooms.length > 1) ...[
                      _RoomPicker(
                        rooms: rooms,
                        selected: room.id,
                        onSelect: (id) => setState(() => _classroomId = id),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    _ClassroomCard(room: room),
                    if (data!.todayMarked) ...[
                      const SizedBox(height: AppSpacing.md),
                      const _DoneBanner(),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            height: 56,
                            label: data.todayMarked
                                ? DashboardStrings.editAttendance
                                : DashboardStrings.takeAttendance,
                            icon: Icons.fact_check_outlined,
                            onPressed: () => _takeAttendance(room.id),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppButton(
                            height: 56,
                            label: DashboardStrings.addProgress,
                            icon: Icons.edit_note_rounded,
                            variant: AppButtonVariant.outlined,
                            onPressed: () => _openStudents(room.id),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _StudentsHeader(
                      count: roomStudents.length,
                      onSeeAll: () => _openStudents(room.id),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _StudentsCard(
                      students: roomStudents.take(_preview).toList(),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _GoldAvatar extends StatelessWidget {
  const _GoldAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.secondary,
      child: Text(
        initials,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: AppColors.text, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _RoomPicker extends StatelessWidget {
  const _RoomPicker({
    required this.rooms,
    required this.selected,
    required this.onSelect,
  });

  final List<Classroom> rooms;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final r in rooms)
          ChoiceChip(
            label: Text(r.name),
            selected: r.id == selected,
            showCheckmark: false,
            labelStyle: r.id == selected
                ? TextStyle(color: scheme.onPrimary)
                : null,
            onSelected: (_) => onSelect(r.id),
          ),
      ],
    );
  }
}

class _ClassroomCard extends StatelessWidget {
  const _ClassroomCard({required this.room});

  final Classroom room;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final onHero = context.tokens.onHero;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: ColoredBox(
        color: context.tokens.hero,
        child: GeoPattern(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DashboardStrings.classTitle(
                    room.name,
                    DataLabels.curriculum(room.curriculum.name),
                  ),
                  style: textTheme.titleLarge?.copyWith(color: onHero),
                ),
                const SizedBox(height: 6),
                Text(
                  DashboardStrings.classInfo(
                    room.enrolledCount,
                    room.supervisor.name,
                  ),
                  style: textTheme.labelLarge?.copyWith(
                    color: onHero.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 16,
                      color: onHero.withValues(alpha: 0.75),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      AppDates.long(AppDates.today()),
                      style: textTheme.labelSmall?.copyWith(
                        color: onHero.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DoneBanner extends StatelessWidget {
  const _DoneBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.success),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              DashboardStrings.attendanceDoneMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentsHeader extends StatelessWidget {
  const _StudentsHeader({required this.count, required this.onSeeAll});

  final int count;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: DashboardStrings.students,
              style: textTheme.titleMedium,
              children: [
                TextSpan(
                  text: ' · $count',
                  style: textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton(onPressed: onSeeAll, child: Text(DashboardStrings.seeAll)),
      ],
    );
  }
}

class _StudentsCard extends StatelessWidget {
  const _StudentsCard({required this.students});

  final List<StudentSummary> students;

  @override
  Widget build(BuildContext context) {
    if (students.isEmpty) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < students.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            PersonTile(
              initials: students[i].initials,
              title: students[i].fullName,
              subtitle: students[i].lastMemorization == null
                  ? DashboardStrings.noProgressYet
                  : '${DashboardStrings.lastSurah(DataLabels.surah(students[i].lastMemorization!.surahName))} · '
                        '${AppDates.relativeFromApi(students[i].lastMemorization!.date)}',
              trailing: StatusChip(
                status: students[i].todayStatus,
                short: true,
              ),
              onTap: () => context.push(Routes.student(students[i].id)),
            ),
          ],
        ],
      ),
    );
  }
}
