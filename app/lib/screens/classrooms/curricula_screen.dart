import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/classroom_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../providers/lookup_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';

class CurriculaScreen extends StatefulWidget {
  const CurriculaScreen({super.key});

  @override
  State<CurriculaScreen> createState() => _CurriculaScreenState();
}

class _CurriculaScreenState extends State<CurriculaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<LookupProvider>().loadCurricula(),
    );
  }

  Future<void> _add() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddCurriculumDialog(),
    );
    if (name == null || !mounted) return;
    final provider = context.read<LookupProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await provider.createCurriculum(name);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? ClassroomStrings.curriculumAdded
              : provider.errorMessage ?? AppStrings.somethingWrong,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LookupProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(ClassroomStrings.curricula)),
      floatingActionButton: FloatingActionButton(
        tooltip: ClassroomStrings.addCurriculum,
        onPressed: _add,
        child: const Icon(Icons.add_rounded),
      ),
      body: AsyncBody(
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        hasData: provider.curricula.isNotEmpty,
        onRetry: provider.loadCurricula,
        builder: (_) => provider.curricula.isEmpty
            ? EmptyState(
                icon: Icons.menu_book_outlined,
                message: ClassroomStrings.noCurricula,
              )
            : RefreshIndicator(
                onRefresh: provider.loadCurricula,
                child: ListView.separated(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  itemCount: provider.curricula.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(
                        DataLabels.curriculum(provider.curricula[i].name),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _AddCurriculumDialog extends StatefulWidget {
  const _AddCurriculumDialog();

  @override
  State<_AddCurriculumDialog> createState() => _AddCurriculumDialogState();
}

class _AddCurriculumDialogState extends State<_AddCurriculumDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(ClassroomStrings.addCurriculum),
      content: Form(
        key: _formKey,
        child: AppTextField(
          label: ClassroomStrings.curriculumName,
          controller: _name,
          validator: Validators.name,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppStrings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_name.text.trim());
            }
          },
          child: Text(ClassroomStrings.add),
        ),
      ],
    );
  }
}
