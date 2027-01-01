import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/classroom_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../data/models/classroom.dart';
import '../../data/models/ref.dart';
import '../../providers/classroom_provider.dart';
import '../../providers/lookup_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/async_body.dart';
import '../../widgets/field_label.dart';

class ClassroomFormScreen extends StatefulWidget {
  const ClassroomFormScreen({super.key, this.classroomId});

  final int? classroomId;

  @override
  State<ClassroomFormScreen> createState() => _ClassroomFormScreenState();
}

class _ClassroomFormScreenState extends State<ClassroomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  final _name = TextEditingController();
  int _maxSize = 20;
  int? _teacherId;
  int? _supervisorId;
  int? _curriculumId;
  bool _saving = false;

  bool get _isEdit => widget.classroomId != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final classrooms = context.read<ClassroomProvider>();
    final lookups = context.read<LookupProvider>();
    if (_isEdit) {
      await classrooms.loadDetails(widget.classroomId!);
      final c = classrooms.classroom;
      if (c != null && mounted) {
        setState(() {
          _name.text = c.name;
          _maxSize = c.maxSize;
          _teacherId = c.teacher.id;
          _supervisorId = c.supervisor.id;
          _curriculumId = c.curriculum.id;
        });
      }
    }
    await lookups.loadClassroomLookups();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final required = Validators.required(value);
    if (required != null) return required;
    return value!.trim().length > 20 ? ClassroomStrings.nameTooLong : null;
  }

  Future<void> _save() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ClassroomProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final ok = await provider.save(
      ClassroomInput(
        name: _name.text.trim(),
        maxSize: _maxSize,
        teacherId: _teacherId!,
        supervisorId: _supervisorId!,
        curriculumId: _curriculumId!,
      ),
      id: widget.classroomId,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      messenger.showSnackBar(SnackBar(content: Text(ClassroomStrings.saved)));
      context.pop();
    } else if (provider.fieldErrors.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? AppStrings.somethingWrong),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lookups = context.watch<LookupProvider>();
    final errors = context.watch<ClassroomProvider>().fieldErrors;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit
              ? ClassroomStrings.editClassroom
              : ClassroomStrings.newClassroom,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: AppButton(
            label: _isEdit
                ? ClassroomStrings.updateClassroom
                : ClassroomStrings.createClassroom,
            icon: Icons.check_rounded,
            isLoading: _saving,
            onPressed: lookups.teachers.isEmpty ? null : _save,
          ),
        ),
      ),
      body: AsyncBody(
        isLoading: lookups.isLoading,
        errorMessage: lookups.errorMessage,
        hasData: lookups.teachers.isNotEmpty,
        onRetry: lookups.loadClassroomLookups,
        builder: (_) => Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            children: [
              AppTextField(
                label: ClassroomStrings.classroomName,
                hint: ClassroomStrings.nameHint,
                controller: _name,
                validator: _validateName,
                errorText: errors['name'],
                helperText: Text(ClassroomStrings.nameHelp),
              ),
              const SizedBox(height: AppSpacing.lg),
              _SizeStepper(
                value: _maxSize,
                errorText: errors['max_size'],
                onChanged: (v) => setState(() => _maxSize = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              _RefPicker(
                label: ClassroomStrings.teacher,
                icon: Icons.badge_outlined,
                hint: ClassroomStrings.chooseTeacher,
                value: _teacherId,
                items: lookups.teachers,
                errorText: errors['teacher_id'],
                onChanged: (v) => setState(() => _teacherId = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              _RefPicker(
                label: ClassroomStrings.supervisor,
                icon: Icons.supervisor_account_outlined,
                hint: ClassroomStrings.chooseSupervisor,
                value: _supervisorId,
                items: lookups.supervisors,
                errorText: errors['supervisor_id'],
                onChanged: (v) => setState(() => _supervisorId = v),
              ),
              const SizedBox(height: AppSpacing.lg),
              _RefPicker(
                label: ClassroomStrings.curriculum,
                icon: Icons.menu_book_outlined,
                hint: ClassroomStrings.chooseCurriculum,
                value: _curriculumId,
                items: lookups.curricula,
                errorText: errors['curriculum_id'],
                onChanged: (v) => setState(() => _curriculumId = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RefPicker extends StatelessWidget {
  const _RefPicker({
    required this.label,
    required this.value,
    required this.items,
    required this.errorText,
    required this.onChanged,
    required this.icon,
    required this.hint,
  });

  final String label;
  final IconData icon;
  final String hint;
  final int? value;
  final List<Ref> items;
  final String? errorText;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          key: ValueKey(value),
          initialValue: items.any((r) => r.id == value) ? value : null,
          isExpanded: true,
          decoration: InputDecoration(
            errorText: errorText,
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
          ),
          items: [
            for (final r in items)
              DropdownMenuItem(
                value: r.id,
                child: Text(DataLabels.curriculum(r.name)),
              ),
          ],
          onChanged: onChanged,
          validator: (v) => v == null ? ClassroomStrings.selectRequired : null,
        ),
      ],
    );
  }
}

class _SizeStepper extends StatelessWidget {
  const _SizeStepper({
    required this.value,
    required this.errorText,
    required this.onChanged,
  });

  final int value;
  final String? errorText;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(ClassroomStrings.maxSize),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              height: AppSpacing.buttonHeight,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                border: Border.all(
                  color: errorText == null ? scheme.outline : scheme.error,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: ClassroomStrings.decrease,
                    color: scheme.primary,
                    onPressed: value > 1 ? () => onChanged(value - 1) : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 56,
                    child: Text(
                      '$value',
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: ClassroomStrings.increase,
                    color: scheme.primary,
                    onPressed: value < 50 ? () => onChanged(value + 1) : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                errorText ?? ClassroomStrings.sizeHelp,
                style: textTheme.bodySmall?.copyWith(
                  color: errorText == null ? null : scheme.error,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
