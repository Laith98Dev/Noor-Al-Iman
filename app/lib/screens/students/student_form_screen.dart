import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/student_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../data/models/classroom.dart';
import '../../data/models/student.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/field_label.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/segmented_picker.dart';

class StudentFormScreen extends StatefulWidget {
  const StudentFormScreen({super.key, this.studentId});

  final int? studentId;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _street = TextEditingController();
  final _zip = TextEditingController();
  final _dob = TextEditingController();
  DateTime? _birthDate;
  String? _gender;
  int? _classroomId;
  String? _city;
  String? _zipError;
  bool _ready = false;

  bool get _isEdit => widget.studentId != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final provider = context.read<StudentProvider>();
    await provider.loadClassrooms();
    if (_isEdit) {
      await provider.loadStudent(widget.studentId!);
      final s = provider.current;
      if (s != null) {
        _first.text = s.firstName;
        _last.text = s.lastName;
        _phone.text = s.phone ?? '';
        _street.text = s.street ?? '';
        _zip.text = s.zipCode;
        _city = s.city;
        _setBirthDate(AppDates.fromApi(s.birthDate));
        _gender = s.gender;
        _classroomId = s.classroom?.id;
      }
    }
    if (mounted) setState(() => _ready = true);
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _phone, _street, _zip, _dob]) {
      c.dispose();
    }
    super.dispose();
  }

  void _setBirthDate(DateTime? date) {
    setState(() => _birthDate = date);
    _dob.text = date == null ? '' : AppDates.short(date);
  }

  Future<void> _checkZip() async {
    final zip = _zip.text.trim();
    if (zip.isEmpty) return;
    final city = await context.read<StudentProvider>().cityForZip(zip);
    if (!mounted) return;
    setState(() {
      _city = city;
      _zipError = city == null ? StudentStrings.unknownZip : null;
    });
  }

  Future<void> _pickDate() async {
    final today = AppDates.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(today.year - 10),
      firstDate: DateTime(today.year - 80),
      lastDate: today.subtract(const Duration(days: 1)),
    );
    if (picked != null) _setBirthDate(picked);
  }

  Future<void> _save() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!_formKey.currentState!.validate() || _zipError != null) return;
    final provider = context.read<StudentProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await provider.save(
      StudentInput(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        zipCode: _zip.text.trim(),
        birthDate: _birthDate == null ? null : AppDates.toApi(_birthDate!),
        gender: _gender,
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        street: _street.text.trim().isEmpty ? null : _street.text.trim(),
        classroomId: _classroomId,
      ),
      id: widget.studentId,
    );
    if (!mounted) return;
    if (saved != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(StudentStrings.studentSaved)),
      );
      context.pop();
    } else if (provider.fieldErrors.isEmpty && provider.errorMessage != null) {
      messenger.showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final errors = provider.fieldErrors;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? StudentStrings.editStudent : StudentStrings.addStudent,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: AppButton(
            label: StudentStrings.saveStudent,
            icon: Icons.check_rounded,
            isLoading: provider.isSaving,
            onPressed: _ready ? _save : null,
          ),
        ),
      ),
      body: !_ready
          ? const LoadingView()
          : Form(
              key: _formKey,
              autovalidateMode: _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: ListView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: '${StudentStrings.firstName} *',
                          hint: StudentStrings.firstNameHint,
                          controller: _first,
                          validator: Validators.name,
                          errorText: errors['first_name'],
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          label: '${StudentStrings.lastName} *',
                          hint: StudentStrings.lastNameHint,
                          controller: _last,
                          validator: Validators.name,
                          errorText: errors['last_name'],
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: StudentStrings.birthDate,
                    hint: StudentStrings.selectDate,
                    controller: _dob,
                    readOnly: true,
                    onTap: _pickDate,
                    prefixIcon: Icons.calendar_month_rounded,
                    errorText: errors['birth_date'],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _GenderPicker(
                    value: _gender,
                    onChanged: (g) => setState(() => _gender = g),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: StudentStrings.phone,
                    hint: StudentStrings.phoneHint,
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                    validator: Validators.phone,
                    errorText: errors['phone'],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _AddressRow(
                    street: _street,
                    zip: _zip,
                    zipError: _zipError ?? errors['zip_code'],
                    city: _city,
                    onZipChanged: (_) => setState(() => _zipError = null),
                    onZipDone: _checkZip,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ClassroomPicker(
                    classrooms: provider.classrooms,
                    value: _classroomId,
                    errorText: errors['classroom_id'],
                    onChanged: (id) => setState(() => _classroomId = id),
                  ),
                ],
              ),
            ),
    );
  }
}

class _GenderPicker extends StatelessWidget {
  const _GenderPicker({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(StudentStrings.gender),
        const SizedBox(height: 6),
        SegmentedPicker<String>(
          options: [
            ('Male', StudentStrings.male),
            ('Female', StudentStrings.female),
          ],
          value: value,
          onChanged: (g) => onChanged(g == value ? null : g),
        ),
      ],
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.street,
    required this.zip,
    required this.zipError,
    required this.city,
    required this.onZipChanged,
    required this.onZipDone,
  });

  final TextEditingController street;
  final TextEditingController zip;
  final String? zipError;
  final String? city;
  final ValueChanged<String> onZipChanged;
  final VoidCallback onZipDone;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: AppTextField(
            label: StudentStrings.street,
            hint: StudentStrings.streetHint,
            controller: street,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 2,
          child: Focus(
            onFocusChange: (hasFocus) {
              if (!hasFocus) onZipDone();
            },
            child: AppTextField(
              label: '${StudentStrings.zipCode} *',
              hint: '11110',
              controller: zip,
              keyboardType: TextInputType.number,
              validator: Validators.required,
              errorText: zipError,
              onChanged: onZipChanged,
              helperText: city == null || zipError != null
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: context.tokens.success,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            StudentStrings.cityLine(city!),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: context.tokens.success),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ClassroomPicker extends StatelessWidget {
  const _ClassroomPicker({
    required this.classrooms,
    required this.value,
    required this.errorText,
    required this.onChanged,
  });

  final List<Classroom> classrooms;
  final int? value;
  final String? errorText;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(StudentStrings.classroom),
        const SizedBox(height: 6),
        DropdownButtonFormField<int?>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: StudentStrings.chooseClassroom,
            prefixIcon: const Icon(Icons.meeting_room_outlined),
            errorText: errorText,
          ),
          items: [
            DropdownMenuItem<int?>(
              value: null,
              child: Text(StudentStrings.noClassroom),
            ),
            for (final c in classrooms)
              DropdownMenuItem<int?>(
                value: c.id,
                enabled: !c.isFull || c.id == value,
                child: Text(
                  c.isFull
                      ? '${c.name} (${StudentStrings.full})'
                      : '${c.name} · ${c.enrolledCount}/${c.maxSize}',
                ),
              ),
          ],
          onChanged: onChanged,
        ),
        if (classrooms.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
            child: Text(
              AppStrings.loading,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
