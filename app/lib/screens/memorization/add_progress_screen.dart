import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/progress_strings.dart';
import '../../core/constants/surahs.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../data/models/memorization_record.dart';
import '../../data/models/student.dart';
import '../../providers/memorization_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/async_body.dart';
import '../../widgets/field_label.dart';
import '../../widgets/person_tile.dart';
import '../../widgets/segmented_picker.dart';

class AddProgressScreen extends StatefulWidget {
  const AddProgressScreen({super.key, required this.studentId});

  final int studentId;

  @override
  State<AddProgressScreen> createState() => _AddProgressScreenState();
}

class _AddProgressScreenState extends State<AddProgressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _date = AppDates.today();
  Surah? _surah;
  bool _surahMissing = false;
  String? _evaluation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<StudentProvider>().loadStudent(widget.studentId),
    );
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseSurah() async {
    final selected = await showModalBottomSheet<Surah>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SurahPicker(selected: _surah),
    );
    if (selected != null && mounted) {
      setState(() {
        _surah = selected;
        _surahMissing = false;
      });
      context.read<MemorizationProvider>().clearFieldError('surah_name');
      _formKey.currentState?.validate();
    }
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: AppDates.today(),
    );
    if (selected != null && mounted) {
      setState(() => _date = selected);
      context.read<MemorizationProvider>().clearFieldError('date');
    }
  }

  String? _verseValidator(String? value, {required bool isToVerse}) {
    final selectedSurah = _surah;
    if (selectedSurah == null) return Validators.required(value);
    final basic = Validators.intInRange(value, 1, selectedSurah.verses);
    if (basic != null) {
      final number = int.tryParse(value?.trim() ?? '');
      return number != null && number > selectedSurah.verses
          ? ProgressStrings.onlyVerseCount(selectedSurah.verses)
          : basic;
    }
    if (isToVerse) {
      final from = int.tryParse(_fromController.text.trim());
      final to = int.parse(value!.trim());
      if (from != null && to < from) return ProgressStrings.invalidRange;
    }
    return null;
  }

  Future<void> _save() async {
    final formOk = _formKey.currentState!.validate();
    if (_surah == null) setState(() => _surahMissing = true);
    if (!formOk || _surah == null) return;
    final provider = context.read<MemorizationProvider>();
    final record = await provider.add(
      widget.studentId,
      MemorizationInput(
        surahName: _surah!.name,
        fromVerse: int.parse(_fromController.text.trim()),
        toVerse: int.parse(_toController.text.trim()),
        date: AppDates.toApi(_date),
        evaluation: _evaluation,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
    if (!mounted) return;
    if (record != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ProgressStrings.progressSaved)));
      context.pop();
    } else {
      _formKey.currentState!.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final students = context.watch<StudentProvider>();
    final progress = context.watch<MemorizationProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(ProgressStrings.title)),
      body: AsyncBody(
        isLoading: students.isLoadingCurrent,
        errorMessage: students.currentError,
        onRetry: () =>
            context.read<StudentProvider>().loadStudent(widget.studentId),
        hasData: students.current?.id == widget.studentId,
        builder: (_) => _ProgressForm(
          formKey: _formKey,
          student: students.current!,
          surah: _surah,
          surahMissing: _surahMissing,
          date: _date,
          evaluation: _evaluation,
          fromController: _fromController,
          toController: _toController,
          notesController: _notesController,
          fieldErrors: progress.fieldErrors,
          isSaving: progress.isSaving,
          onChooseSurah: _chooseSurah,
          onChooseDate: _chooseDate,
          onEvaluationChanged: (value) => setState(() => _evaluation = value),
          verseValidator: _verseValidator,
          onFieldChanged: progress.clearFieldError,
          onSave: _save,
        ),
      ),
    );
  }
}

class _ProgressForm extends StatelessWidget {
  const _ProgressForm({
    required this.formKey,
    required this.student,
    required this.surah,
    required this.surahMissing,
    required this.date,
    required this.evaluation,
    required this.fromController,
    required this.toController,
    required this.notesController,
    required this.fieldErrors,
    required this.isSaving,
    required this.onChooseSurah,
    required this.onChooseDate,
    required this.onEvaluationChanged,
    required this.verseValidator,
    required this.onFieldChanged,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final Student student;
  final Surah? surah;
  final bool surahMissing;
  final DateTime date;
  final String? evaluation;
  final TextEditingController fromController;
  final TextEditingController toController;
  final TextEditingController notesController;
  final Map<String, String> fieldErrors;
  final bool isSaving;
  final VoidCallback onChooseSurah;
  final VoidCallback onChooseDate;
  final ValueChanged<String?> onEvaluationChanged;
  final String? Function(String?, {required bool isToVerse}) verseValidator;
  final ValueChanged<String> onFieldChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Form(
      key: formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StudentHeader(student: student),
                  const SizedBox(height: AppSpacing.xl),
                  _SurahField(
                    surah: surah,
                    errorText:
                        fieldErrors['surah_name'] ??
                        (surahMissing ? ProgressStrings.selectSurah : null),
                    onTap: onChooseSurah,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: ProgressStrings.fromVerse,
                          controller: fromController,
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              verseValidator(value, isToVerse: false),
                          errorText: fieldErrors['from_verse'],
                          onChanged: (_) {
                            onFieldChanged('from_verse');
                            formKey.currentState?.validate();
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: AppTextField(
                          label: ProgressStrings.toVerse,
                          controller: toController,
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              verseValidator(value, isToVerse: true),
                          errorText: fieldErrors['to_verse'],
                          onChanged: (_) {
                            onFieldChanged('to_verse');
                            formKey.currentState?.validate();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _DateField(
                    date: date,
                    errorText: fieldErrors['date'],
                    onTap: onChooseDate,
                  ),
                  const SizedBox(height: 14),
                  _EvaluationSelector(
                    value: evaluation,
                    onChanged: onEvaluationChanged,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppTextField(
                    label: ProgressStrings.notesLabel,
                    controller: notesController,
                    hint: ProgressStrings.notesHint,
                    maxLines: 4,
                    errorText: fieldErrors['notes'],
                    validator: (value) => value != null && value.length > 200
                        ? ProgressStrings.notesTooLong
                        : null,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: AppButton(
              label: ProgressStrings.saveRecord,
              icon: Icons.check_rounded,
              isLoading: isSaving,
              onPressed: onSave,
            ),
          ),
        ],
      ),
    ),
  );
}

class _StudentHeader extends StatelessWidget {
  const _StudentHeader({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: PersonTile(
        initials: student.initials,
        title: student.fullName,
        trailing: student.classroom == null
            ? null
            : Container(
                height: 24,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
                alignment: AlignmentDirectional.center,
                decoration: ShapeDecoration(
                  color: scheme.primaryContainer,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  student.classroom!.name,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
      ),
    );
  }
}

class _SurahField extends StatelessWidget {
  const _SurahField({
    required this.surah,
    required this.errorText,
    required this.onTap,
  });
  final Surah? surah;
  final String? errorText;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FieldLabel(ProgressStrings.surah),
      const SizedBox(height: 6),
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        child: InputDecorator(
          decoration: InputDecoration(
            errorText: errorText,
            prefixIcon: const Icon(Icons.menu_book_outlined, size: 20),
            suffixIcon: const Icon(Icons.expand_more_rounded),
          ),
          child: Text(
            surah == null
                ? ProgressStrings.chooseSurah
                : ProgressStrings.surahDisplay(surah!.label, surah!.verses),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: surah == null
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : null,
            ),
          ),
        ),
      ),
    ],
  );
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.errorText,
    required this.onTap,
  });

  final DateTime date;
  final String? errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FieldLabel(ProgressStrings.date),
      const SizedBox(height: 6),
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        child: InputDecorator(
          decoration: InputDecoration(
            errorText: errorText,
            prefixIcon: const Icon(Icons.calendar_month_outlined, size: 20),
          ),
          child: Text(AppDates.long(date)),
        ),
      ),
    ],
  );
}

class _EvaluationSelector extends StatelessWidget {
  const _EvaluationSelector({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(ProgressStrings.evaluation),
        const SizedBox(height: 6),
        SegmentedPicker<String>(
          options: [
            ('Weak', ProgressStrings.weak),
            ('Good', ProgressStrings.good),
            ('Very good', ProgressStrings.veryGood),
            ('Excellent', ProgressStrings.excellent),
          ],
          value: value,
          onChanged: (v) => onChanged(v == value ? null : v),
        ),
      ],
    );
  }
}

class _SurahPicker extends StatefulWidget {
  const _SurahPicker({this.selected});
  final Surah? selected;
  @override
  State<_SurahPicker> createState() => _SurahPickerState();
}

class _SurahPickerState extends State<_SurahPicker> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final matches = surahs
        .where(
          (item) =>
              item.name.toLowerCase().contains(_query.toLowerCase()) ||
              item.arabicName.contains(_query.trim()),
        )
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.85,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ProgressStrings.chooseSurah,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: ProgressStrings.searchSurahs,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ListView.separated(
                  itemCount: matches.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final item = matches[index];
                    return ListTile(
                      onTap: () => Navigator.pop(context, item),
                      leading: CircleAvatar(
                        child: Text(item.number.toString()),
                      ),
                      title: Text(item.label),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(ProgressStrings.verseCount(item.verses)),
                          if (item.number == widget.selected?.number)
                            const Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: AppSpacing.sm,
                              ),
                              child: Icon(Icons.check_rounded),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
