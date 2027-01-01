import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/classroom_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/app_user.dart';
import '../../data/models/classroom.dart';
import '../../data/models/student.dart';
import '../../providers/auth_provider.dart';
import '../../providers/classroom_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/person_tile.dart';
import 'widgets/capacity_badge.dart';
import 'widgets/enroll_sheet.dart';

class ClassroomDetailsScreen extends StatefulWidget {
  const ClassroomDetailsScreen({super.key, required this.classroomId});

  final int classroomId;

  @override
  State<ClassroomDetailsScreen> createState() => _ClassroomDetailsScreenState();
}

class _ClassroomDetailsScreenState extends State<ClassroomDetailsScreen> {
  static const _preview = 5;
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() =>
      context.read<ClassroomProvider>().loadDetails(widget.classroomId);

  Future<void> _remove(StudentSummary student) async {
    final provider = context.read<ClassroomProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ConfirmDialog.show(
      context,
      title: ClassroomStrings.removeStudent,
      message: '${ClassroomStrings.removeStudentMessage}\n${student.fullName}',
      confirmLabel: ClassroomStrings.removeStudent,
      danger: true,
    );
    if (!ok) return;
    final done = await provider.removeStudent(widget.classroomId, student.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          done
              ? ClassroomStrings.studentRemoved
              : provider.errorMessage ?? AppStrings.somethingWrong,
        ),
      ),
    );
  }

  Future<void> _edit() async {
    await context.push(Routes.classroomEdit(widget.classroomId));
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomProvider>();
    final isAdmin = context.watch<AuthProvider>().role == UserRole.admin;
    final classroom = provider.classroom?.id == widget.classroomId
        ? provider.classroom
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          classroom == null
              ? ClassroomStrings.classroom
              : ClassroomStrings.title(classroom.name),
        ),
        actions: [
          if (isAdmin && classroom != null)
            PopupMenuButton<int>(
              onSelected: (_) => _edit(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 0,
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text(ClassroomStrings.editClassroomAction),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: AsyncBody(
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        hasData: classroom != null,
        onRetry: _load,
        builder: (_) {
          final students = provider.students;
          final shown = _showAll ? students : students.take(_preview).toList();
          return RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              children: [
                _InfoCard(classroom: classroom!),
                if (classroom.isFull && isAdmin) ...[
                  const SizedBox(height: AppSpacing.md),
                  const _FullBanner(),
                ],
                const SizedBox(height: AppSpacing.md),
                _StudentsHeader(
                  count: students.length,
                  canEnroll: isAdmin && !classroom.isFull,
                  onEnroll: () => showEnrollSheet(context, classroom),
                ),
                if (students.isEmpty)
                  EmptyState(
                    icon: Icons.people_outline_rounded,
                    message: ClassroomStrings.noStudents,
                  )
                else
                  _StudentsCard(
                    students: shown,
                    hasMore: !_showAll && students.length > _preview,
                    onShowAll: () => setState(() => _showAll = true),
                    onRemove: isAdmin ? _remove : null,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.classroom});

  final Classroom classroom;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              children: [
                _Info(
                  label: ClassroomStrings.teacherLabel,
                  value: classroom.teacher.name,
                ),
                _Info(
                  label: ClassroomStrings.supervisorLabel,
                  value: classroom.supervisor.name,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Info(
                  label: ClassroomStrings.curriculumLabel,
                  value: DataLabels.curriculum(classroom.curriculum.name),
                ),
                _Info(
                  label: ClassroomStrings.capacity,
                  value: '${classroom.enrolledCount} / ${classroom.maxSize}',
                  below: CapacityBar(classroom: classroom),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value, this.below});

  final String label;
  final String value;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium,
          ),
          if (below != null) ...[const SizedBox(height: 6), below!],
        ],
      ),
    );
  }
}

class _FullBanner extends StatelessWidget {
  const _FullBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              ClassroomStrings.fullMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentsHeader extends StatelessWidget {
  const _StudentsHeader({
    required this.count,
    required this.canEnroll,
    required this.onEnroll,
  });

  final int count;
  final bool canEnroll;
  final VoidCallback onEnroll;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: ClassroomStrings.enrolledStudents,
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
        if (canEnroll)
          TextButton.icon(
            onPressed: onEnroll,
            icon: const Icon(Icons.add_rounded),
            label: Text(ClassroomStrings.enroll),
          ),
      ],
    );
  }
}

class _StudentsCard extends StatelessWidget {
  const _StudentsCard({
    required this.students,
    required this.hasMore,
    required this.onShowAll,
    required this.onRemove,
  });

  final List<StudentSummary> students;
  final bool hasMore;
  final VoidCallback onShowAll;
  final ValueChanged<StudentSummary>? onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < students.length; i++) ...[
            if (i > 0) const Divider(),
            PersonTile(
              initials: students[i].initials,
              title: students[i].fullName,
              subtitle: ClassroomStrings.studentId(students[i].id),
              onTap: () => context.push(Routes.student(students[i].id)),
              trailing: onRemove == null
                  ? null
                  : IconButton(
                      tooltip: ClassroomStrings.removeStudent,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => onRemove!(students[i]),
                    ),
            ),
          ],
          if (hasMore) ...[
            const Divider(),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: TextButton(
                onPressed: onShowAll,
                child: Text(ClassroomStrings.showAll),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
