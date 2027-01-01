import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/attendance_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/attendance_record.dart';
import '../../providers/attendance_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/async_body.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/initials_avatar.dart';

class TakeAttendanceScreen extends StatefulWidget {
  const TakeAttendanceScreen({super.key, required this.classroomId});

  final int classroomId;

  @override
  State<TakeAttendanceScreen> createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends State<TakeAttendanceScreen> {
  DateTime _date = AppDates.today();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() => context.read<AttendanceProvider>().load(
    widget.classroomId,
    AppDates.toApi(_date),
  );

  /// Asks before throwing away marks that were not saved.
  Future<bool> _confirmLeave() async {
    if (!context.read<AttendanceProvider>().hasUnsavedChanges) return true;
    return ConfirmDialog.show(
      context,
      title: AttendanceStrings.unsavedTitle,
      message: AttendanceStrings.unsavedMessage,
      confirmLabel: AttendanceStrings.leave,
      danger: true,
    );
  }

  Future<void> _changeDate(DateTime date) async {
    if (date == _date || AppDates.isFuture(date)) return;
    if (!await _confirmLeave() || !mounted) return;
    setState(() => _date = date);
    await _load();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 1),
      lastDate: AppDates.today(),
    );
    if (picked != null) await _changeDate(picked);
  }

  Future<void> _save() async {
    final provider = context.read<AttendanceProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await provider.save(widget.classroomId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? AttendanceStrings.attendanceSaved
              : provider.errorMessage ?? AppStrings.somethingWrong,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceProvider>();
    final sheet = provider.sheet;

    return PopScope(
      canPop: !provider.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmLeave()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AttendanceStrings.appBarTitle(provider.classroom?.name ?? ''),
          ),
        ),
        bottomNavigationBar: sheet == null
            ? null
            : _SaveBar(
                label: AttendanceStrings.saveButton(
                  provider.hasExistingRecords,
                  provider.markedCount,
                  provider.totalCount,
                ),
                isSaving: provider.isSaving,
                onSave: provider.canSave ? _save : null,
              ),
        body: Column(
          children: [
            _DateBar(
              date: _date,
              onPick: _pickDate,
              onPrevious: () =>
                  _changeDate(_date.subtract(const Duration(days: 1))),
              onNext: _date == AppDates.today()
                  ? null
                  : () => _changeDate(_date.add(const Duration(days: 1))),
            ),
            Expanded(
              child: AsyncBody(
                isLoading: provider.isLoading,
                errorMessage: provider.errorMessage,
                hasData: sheet != null,
                onRetry: _load,
                builder: (_) => ListView(
                  children: [
                    if (provider.hasExistingRecords) const _SavedBanner(),
                    _ProgressRow(
                      marked: provider.markedCount,
                      total: provider.totalCount,
                      onMarkAll: provider.markAllPresent,
                    ),
                    _Rows(rows: sheet!.records),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar({
    required this.date,
    required this.onPick,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime date;
  final VoidCallback onPick;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isToday = date == AppDates.today();
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outline)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            color: scheme.primary,
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month_outlined, color: scheme.onSurface),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    AppDates.dayFromApi(AppDates.toApi(date)),
                    style: textTheme.titleMedium,
                  ),
                  if (isToday) ...[
                    const SizedBox(width: AppSpacing.sm),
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
                        AttendanceStrings.today,
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            color: scheme.onSurfaceVariant,
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _SavedBanner extends StatelessWidget {
  const _SavedBanner();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: tokens.successContainer,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, color: tokens.success, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AttendanceStrings.alreadySaved,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: tokens.success),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.marked,
    required this.total,
    required this.onMarkAll,
  });

  final int marked;
  final int total;
  final VoidCallback onMarkAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                AttendanceStrings.progress(marked, total),
                style: textTheme.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            ActionChip(
              onPressed: marked == total ? null : onMarkAll,
              avatar: Icon(
                Icons.done_all_rounded,
                size: 18,
                color: scheme.onPrimaryContainer,
              ),
              label: Text(AttendanceStrings.markAllPresent),
              labelStyle: textTheme.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
              backgroundColor: scheme.primaryContainer,
              side: BorderSide.none,
              shape: const StadiumBorder(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({required this.rows});

  final List<AttendanceRow> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.symmetric(horizontal: BorderSide(color: scheme.outline)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(),
            _StudentRow(row: rows[i]),
          ],
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.row});

  final AttendanceRow row;

  Future<void> _editNote(BuildContext context) async {
    final provider = context.read<AttendanceProvider>();
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _NoteSheet(name: row.student.fullName, initial: row.notes ?? ''),
    );
    if (note != null) provider.setNote(row.student.id, note);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final hasNote = row.notes != null && row.notes!.isNotEmpty;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            InitialsAvatar(initials: row.student.initials, radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.student.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  InkWell(
                    onTap: () => _editNote(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasNote
                              ? Icons.sticky_note_2_outlined
                              : Icons.add_rounded,
                          size: 16,
                          color: hasNote
                              ? tokens.warningText
                              : Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            hasNote ? row.notes! : AttendanceStrings.addNote,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge?.copyWith(
                              color: hasNote
                                  ? tokens.warningText
                                  : Theme.of(context).colorScheme.primary,
                              fontWeight: hasNote
                                  ? FontWeight.w400
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _StatusPalette(
              studentName: row.student.fullName,
              value: row.status,
              onChanged: (status) => context
                  .read<AttendanceProvider>()
                  .setStatus(row.student.id, status),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPalette extends StatelessWidget {
  const _StatusPalette({
    required this.studentName,
    required this.value,
    required this.onChanged,
  });

  final String studentName;
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final options = [
      ('Present', AttendanceStrings.presentShort, t.success, Colors.white),
      ('Absent', AttendanceStrings.absentShort, t.error, Colors.white),
      ('Late', AttendanceStrings.lateShort, t.warning, const Color(0xFF1F2937)),
    ];
    return Semantics(
      label: studentName,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            _StatusButton(
              letter: options[i].$2,
              label: options[i].$1,
              selected: value == options[i].$1,
              fill: options[i].$3,
              onFill: options[i].$4,
              onTap: () => onChanged(options[i].$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.letter,
    required this.label,
    required this.selected,
    required this.fill,
    required this.onFill,
    required this.onTap,
  });

  final String letter;
  final String label;
  final bool selected;
  final Color fill;
  final Color onFill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? fill : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          side: BorderSide(color: selected ? fill : scheme.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? onFill : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.name, required this.initial});

  final String name;
  final String initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AttendanceStrings.note,
              controller: _controller,
              maxLines: 3,
              validator: (v) => (v ?? '').trim().length > 100
                  ? AttendanceStrings.noteTooLong
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: AttendanceStrings.saveNote,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  Navigator.of(context).pop(_controller.text.trim());
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.label,
    required this.isSaving,
    required this.onSave,
  });

  final String label;
  final bool isSaving;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: AppButton(
            label: label,
            isLoading: isSaving,
            onPressed: onSave,
          ),
        ),
      ),
    );
  }
}
