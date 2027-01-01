import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/student_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../data/models/student.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/async_body.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/stat_card.dart';
import 'delete_student_flow.dart';
import 'tabs/attendance_tab.dart';
import 'tabs/gifts_tab.dart';
import 'tabs/progress_tab.dart';

enum _MenuAction { edit, toggleActive, delete }

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key, required this.studentId});

  final int studentId;

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() =>
      context.read<StudentProvider>().loadStudent(widget.studentId);

  Future<void> _onMenu(_MenuAction action, Student student) async {
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case _MenuAction.edit:
        await context.push(Routes.studentEdit(student.id));
        if (mounted) _load();
      case _MenuAction.toggleActive:
        final ok = await context.read<StudentProvider>().setActive(
          student.id,
          !student.isActive,
        );
        if (ok) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                student.isActive
                    ? StudentStrings.markedInactive
                    : StudentStrings.markedActive,
              ),
            ),
          );
        }
      case _MenuAction.delete:
        await deleteStudentFlow(context, student.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final role = context.watch<AuthProvider>().role;
    final student = provider.current?.id == widget.studentId
        ? provider.current
        : null;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(StudentStrings.profile),
          actions: [
            if (role == UserRole.admin && student != null) ...[
              IconButton(
                tooltip: StudentStrings.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _onMenu(_MenuAction.edit, student),
              ),
              _AdminMenu(
                isActive: student.isActive,
                onSelected: (a) => _onMenu(a, student),
              ),
            ],
          ],
        ),
        bottomNavigationBar: role == UserRole.teacher && student != null
            ? _TeacherActions(studentId: student.id, onDone: _load)
            : null,
        body: AsyncBody(
          isLoading: provider.isLoadingCurrent,
          errorMessage: provider.currentError,
          hasData: student != null,
          onRetry: _load,
          builder: (_) => NestedScrollView(
            headerSliverBuilder: (_, _) => [
              SliverToBoxAdapter(child: _Header(student: student!)),
              const SliverToBoxAdapter(
                child: TabBar(
                  tabs: [
                    Tab(text: StudentStrings.progress),
                    Tab(text: StudentStrings.attendance),
                    Tab(text: StudentStrings.gifts),
                  ],
                ),
              ),
            ],
            body: TabBarView(
              children: [
                ProgressTab(studentId: widget.studentId),
                AttendanceTab(studentId: widget.studentId),
                GiftsTab(studentId: widget.studentId),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminMenu extends StatelessWidget {
  const _AdminMenu({required this.isActive, required this.onSelected});

  final bool isActive;
  final ValueChanged<_MenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_MenuAction>(
      onSelected: onSelected,
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: _MenuAction.edit,
          child: ListTile(
            leading: Icon(Icons.edit_outlined),
            title: Text(StudentStrings.edit),
          ),
        ),
        PopupMenuItem(
          value: _MenuAction.toggleActive,
          child: ListTile(
            leading: Icon(
              isActive ? Icons.person_off_outlined : Icons.person_outline,
            ),
            title: Text(
              isActive
                  ? StudentStrings.markInactive
                  : StudentStrings.markActive,
            ),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: _MenuAction.delete,
          child: ListTile(
            leading: Icon(Icons.delete_outline_rounded, color: AppColors.error),
            title: Text(
              StudentStrings.delete,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rate = student.stats.attendanceRate;
    final details = [
      StudentStrings.idLine(student.id),
      if (student.classroom != null)
        StudentStrings.classLine(student.classroom!.name),
      if (student.age != null) StudentStrings.ageLine(student.age!),
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        children: [
          InitialsAvatar(initials: student.initials, radius: 44),
          const SizedBox(height: 10),
          Text(
            student.fullName,
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          const SizedBox(height: AppSpacing.xs),
          Text(details.join(' · '), style: textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          _ActiveBadge(isActive: student.isActive),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  value: '${student.stats.memorizationCount}',
                  label: StudentStrings.surahs,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatCard(
                  value: rate == null ? '-' : '${(rate * 100).round()}%',
                  label: StudentStrings.attendance,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatCard(
                  value: '${student.stats.giftsCount}',
                  label: StudentStrings.gifts,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bg = isActive ? tokens.successContainer : tokens.surface2;
    final fg = isActive
        ? tokens.success
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      height: 24,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 10, color: fg),
          const SizedBox(width: AppSpacing.xs),
          Text(
            isActive ? StudentStrings.active : StudentStrings.inactive,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _TeacherActions extends StatelessWidget {
  const _TeacherActions({required this.studentId, required this.onDone});

  final int studentId;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: StudentStrings.addProgress,
                icon: Icons.edit_note_rounded,
                onPressed: () async {
                  await context.push(Routes.studentProgress(studentId));
                  onDone();
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(
                label: StudentStrings.giveGift,
                icon: Icons.card_giftcard_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: () async {
                  await context.push(Routes.studentGift(studentId));
                  onDone();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
