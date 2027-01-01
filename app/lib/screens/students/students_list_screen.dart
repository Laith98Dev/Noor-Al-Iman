import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/student_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/app_user.dart';
import '../../data/models/student.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/person_tile.dart';
import '../../widgets/status_chip.dart';

class StudentsListScreen extends StatefulWidget {
  const StudentsListScreen({super.key});

  @override
  State<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends State<StudentsListScreen> {
  Timer? _debounce;
  late final TextEditingController _search = TextEditingController(
    text: context.read<StudentProvider>().search,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<StudentProvider>().load(),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    context.read<StudentProvider>().setSearch('');
    setState(() {});
  }

  void _onSearch(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => context.read<StudentProvider>().setSearch(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final isAdmin = context.watch<AuthProvider>().role == UserRole.admin;

    return Scaffold(
      appBar: AppBar(title: Text(StudentStrings.students)),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              tooltip: StudentStrings.addStudent,
              onPressed: () => context.push(Routes.studentNew),
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: StudentStrings.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: StudentStrings.clearSearch,
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          _ClassroomChips(provider: provider),
          Expanded(
            child: AsyncBody(
              isLoading: provider.isLoading,
              errorMessage: provider.errorMessage,
              hasData: provider.students.isNotEmpty,
              onRetry: provider.load,
              builder: (_) => _StudentList(provider: provider),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassroomChips extends StatelessWidget {
  const _ClassroomChips({required this.provider});

  final StudentProvider provider;

  @override
  Widget build(BuildContext context) {
    final chips = provider.classroomChips;
    if (chips.length < 2) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
        ),
        children: [
          _chip(context, StudentStrings.all, null),
          for (final c in chips) _chip(context, c.name, c.id),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, int? id) {
    final selected = provider.classroomFilter == id;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: selected
            ? TextStyle(color: Theme.of(context).colorScheme.onPrimary)
            : null,
        onSelected: (_) => provider.setClassroomFilter(id),
      ),
    );
  }
}

class _StudentList extends StatelessWidget {
  const _StudentList({required this.provider});

  final StudentProvider provider;

  @override
  Widget build(BuildContext context) {
    final students = provider.visible;
    if (students.isEmpty) {
      final searching = provider.search.trim().isNotEmpty;
      return RefreshIndicator(
        onRefresh: provider.load,
        child: ListView(
          children: [
            const SizedBox(height: AppSpacing.xxl),
            EmptyState(
              icon: searching
                  ? Icons.search_off_rounded
                  : Icons.people_outline_rounded,
              message: searching
                  ? StudentStrings.emptySearch
                  : StudentStrings.emptyList,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl * 2,
        ),
        children: [
          Text(
            StudentStrings.count(students.length),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < students.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _StudentTile(student: students[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({required this.student});

  final StudentSummary student;

  @override
  Widget build(BuildContext context) {
    final parts = [
      StudentStrings.idLine(student.id),
      if (student.classroom != null)
        StudentStrings.classLine(student.classroom!.name),
      if (!student.isActive) StudentStrings.inactive,
      if (student.lastMemorization != null)
        StudentStrings.lastSurah(
          DataLabels.surah(student.lastMemorization!.surahName),
        ),
    ];
    return PersonTile(
      initials: student.initials,
      title: student.fullName,
      subtitle: parts.join(' · '),
      trailing: student.todayStatus == null
          ? null
          : StatusChip(status: student.todayStatus, short: true),
      onTap: () => context.push(Routes.student(student.id)),
    );
  }
}
