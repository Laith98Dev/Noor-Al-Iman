import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/gift_strings.dart';
import '../../core/constants/student_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/gift.dart';
import '../../providers/gift_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/async_body.dart';
import '../../widgets/person_tile.dart';
import 'widgets/gift_icon.dart';
import '../../widgets/pressable.dart';

class GiveGiftScreen extends StatefulWidget {
  const GiveGiftScreen({super.key, required this.studentId});

  final int studentId;

  @override
  State<GiveGiftScreen> createState() => _GiveGiftScreenState();
}

class _GiveGiftScreenState extends State<GiveGiftScreen> {
  final _dateText = TextEditingController();
  String? _selected;
  DateTime _date = AppDates.today();

  @override
  void initState() {
    super.initState();
    _dateText.text = AppDates.long(_date);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GiftProvider>().loadTypes();
      final students = context.read<StudentProvider>();
      if (students.current?.id != widget.studentId) {
        students.loadStudent(widget.studentId);
      }
    });
  }

  @override
  void dispose() {
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 1),
      lastDate: AppDates.today(),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
      _dateText.text = AppDates.long(picked);
      context.read<GiftProvider>().clearGiveErrors();
    }
  }

  Future<void> _give() async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<GiftProvider>().give(
      widget.studentId,
      _selected!,
      AppDates.toApi(_date),
    );
    if (!mounted) return;
    if (error == null) {
      messenger.showSnackBar(SnackBar(content: Text(GiftStrings.given)));
      context.pop();
    } else if (!context.read<GiftProvider>().giveErrors.containsKey('date')) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final gifts = context.watch<GiftProvider>();
    final current = context.watch<StudentProvider>().current;
    final student = current?.id == widget.studentId ? current : null;

    return Scaffold(
      appBar: AppBar(title: Text(GiftStrings.giveGift)),
      bottomNavigationBar: _GiveBar(
        hint: _selected == null || student == null
            ? null
            : GiftStrings.giving(
                DataLabels.gift(_selected!),
                student.firstName,
              ),
        isSaving: gifts.isSaving,
        onGive: _selected == null ? null : _give,
      ),
      body: AsyncBody(
        isLoading: gifts.isLoading,
        errorMessage: gifts.errorMessage,
        hasData: gifts.types.isNotEmpty,
        onRetry: gifts.loadTypes,
        builder: (_) => ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            if (student != null)
              Card(
                child: PersonTile(
                  initials: student.initials,
                  title: student.fullName,
                  subtitle: student.classroom == null
                      ? null
                      : StudentStrings.classLine(student.classroom!.name),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    GiftStrings.chooseGift,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  GiftStrings.pickOne,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _GiftGrid(
              types: gifts.types,
              selected: _selected,
              onSelect: (name) => setState(() => _selected = name),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: GiftStrings.date,
              controller: _dateText,
              readOnly: true,
              onTap: _pickDate,
              prefixIcon: Icons.calendar_month_rounded,
              errorText: gifts.giveErrors['date'],
            ),
          ],
        ),
      ),
    );
  }
}

class _GiftGrid extends StatelessWidget {
  const _GiftGrid({
    required this.types,
    required this.selected,
    required this.onSelect,
  });

  final List<GiftType> types;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        mainAxisExtent: 112,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final type in types)
          _GiftTile(
            name: type.name,
            selected: type.name == selected,
            onTap: () => onSelect(type.name),
          ),
      ],
    );
  }
}

class _GiftTile extends StatelessWidget {
  const _GiftTile({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Pressable(
        child: Material(
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            side: BorderSide(
              color: selected ? AppColors.secondary : scheme.outline,
              width: selected ? 3 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GiftIcon(name: name),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        DataLabels.gift(name),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const PositionedDirectional(
                    top: AppSpacing.sm,
                    end: AppSpacing.sm,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.secondary,
                      child: Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: AppColors.text,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GiveBar extends StatelessWidget {
  const _GiveBar({
    required this.hint,
    required this.isSaving,
    required this.onGive,
  });

  final String? hint;
  final bool isSaving;
  final VoidCallback? onGive;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hint != null) ...[
              Text(hint!, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppButton(
              label: GiftStrings.giveGift,
              icon: Icons.card_giftcard_rounded,
              isLoading: isSaving,
              onPressed: onGive,
            ),
          ],
        ),
      ),
    );
  }
}
