import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/classroom_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/app_user.dart';
import '../../data/models/classroom.dart';
import '../../providers/auth_provider.dart';
import '../../providers/classroom_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import 'widgets/capacity_badge.dart';
import '../../widgets/pressable.dart';

class ClassroomsListScreen extends StatefulWidget {
  const ClassroomsListScreen({super.key});

  @override
  State<ClassroomsListScreen> createState() => _ClassroomsListScreenState();
}

class _ClassroomsListScreenState extends State<ClassroomsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ClassroomProvider>().loadClassrooms(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassroomProvider>();
    final isAdmin = context.watch<AuthProvider>().role == UserRole.admin;

    return Scaffold(
      appBar: AppBar(title: Text(ClassroomStrings.classrooms)),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              tooltip: ClassroomStrings.newClassroom,
              onPressed: () => context.push(Routes.classroomNew),
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: AsyncBody(
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        hasData: provider.classrooms.isNotEmpty,
        onRetry: provider.loadClassrooms,
        builder: (_) => RefreshIndicator(
          onRefresh: provider.loadClassrooms,
          child: provider.classrooms.isEmpty
              ? ListView(
                  children: [
                    SizedBox(height: AppSpacing.xxl),
                    EmptyState(
                      icon: Icons.school_outlined,
                      message: ClassroomStrings.noClassrooms,
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.xxl * 2,
                  ),
                  itemCount: provider.classrooms.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) =>
                      _ClassroomCard(classroom: provider.classrooms[i]),
                ),
        ),
      ),
    );
  }
}

class _ClassroomCard extends StatelessWidget {
  const _ClassroomCard({required this.classroom});

  final Classroom classroom;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Pressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.classroom(classroom.id)),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ClassroomStrings.title(classroom.name),
                        style: textTheme.titleLarge,
                      ),
                    ),
                    CapacityBadge(classroom: classroom),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      DataLabels.curriculum(classroom.curriculum.name),
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${ClassroomStrings.teacherLine(classroom.teacher.name)} · '
                  '${ClassroomStrings.supervisorLine(classroom.supervisor.name)}',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                CapacityBar(classroom: classroom),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
