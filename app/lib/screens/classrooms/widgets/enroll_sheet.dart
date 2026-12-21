import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/classroom_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/classroom.dart';
import '../../../providers/classroom_provider.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/initials_avatar.dart';
import '../../../widgets/loading_view.dart';

Future<void> showEnrollSheet(BuildContext context, Classroom classroom) async {
  final messenger = ScaffoldMessenger.of(context);
  final enrolled = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EnrollSheet(classroom: classroom),
  );
  if (enrolled == true) {
    messenger.showSnackBar(
      const SnackBar(content: Text(ClassroomStrings.studentsEnrolled)),
    );
  }
}

class _EnrollSheet extends StatefulWidget {
  const _EnrollSheet({required this.classroom});

  final Classroom classroom;

  @override
  State<_EnrollSheet> createState() => _EnrollSheetState();
}

class _EnrollSheetState extends State<_EnrollSheet> {
  final _selected = <int>{};
  String _query = '';
  bool _loading = true;
  bool _saving = false;

  int get _seats => widget.classroom.maxSize - widget.classroom.enrolledCount;

  @override
  void initState() {
    super.initState();
    context.read<ClassroomProvider>().loadUnassigned().whenComplete(() {
      if (mounted) setState(() => _loading = false);
    });
  }

  Future<void> _enroll() async {
    setState(() => _saving = true);
    final provider = context.read<ClassroomProvider>();
    final ok = await provider.enroll(widget.classroom.id, _selected.toList());
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? AppStrings.somethingWrong),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ClassroomProvider>().unassignedStudents;
    final students = all
        .where((s) => s.fullName.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ClassroomStrings.unassignedStudents,
              style: textTheme.titleLarge,
            ),
            Text(ClassroomStrings.seats(_seats), style: textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: ClassroomStrings.searchUnassigned,
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: _loading
                  ? const LoadingView()
                  : students.isEmpty
                  ? const EmptyState(
                      icon: Icons.how_to_reg_outlined,
                      message: ClassroomStrings.noUnassigned,
                    )
                  : ListView(
                      children: [
                        for (final s in students)
                          CheckboxListTile(
                            value: _selected.contains(s.id),
                            onChanged: (checked) => setState(() {
                              if (checked == true &&
                                  _selected.length < _seats) {
                                _selected.add(s.id);
                              } else {
                                _selected.remove(s.id);
                              }
                            }),
                            secondary: InitialsAvatar(initials: s.initials),
                            title: Text(s.fullName),
                            subtitle: Text(ClassroomStrings.studentId(s.id)),
                            controlAffinity: ListTileControlAffinity.trailing,
                          ),
                      ],
                    ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.md,
                ),
                child: AppButton(
                  label: ClassroomStrings.enrollCount(_selected.length),
                  isLoading: _saving,
                  onPressed: _selected.isEmpty ? null : _enroll,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
