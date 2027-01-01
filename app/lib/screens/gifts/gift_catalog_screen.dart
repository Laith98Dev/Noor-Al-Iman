import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/data_labels.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/gift_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../data/models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gift_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import 'widgets/gift_icon.dart';

class GiftCatalogScreen extends StatefulWidget {
  const GiftCatalogScreen({super.key});

  @override
  State<GiftCatalogScreen> createState() => _GiftCatalogScreenState();
}

class _GiftCatalogScreenState extends State<GiftCatalogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<GiftProvider>().loadTypes(),
    );
  }

  Future<void> _add() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NewGiftDialog(),
    );
    if (name == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<GiftProvider>().addType(name);
    messenger.showSnackBar(SnackBar(content: Text(error ?? GiftStrings.added)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GiftProvider>();
    final isAdmin = context.watch<AuthProvider>().role == UserRole.admin;

    return Scaffold(
      appBar: AppBar(title: Text(GiftStrings.catalog)),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              tooltip: GiftStrings.newGift,
              onPressed: _add,
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: AsyncBody(
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        hasData: provider.types.isNotEmpty,
        onRetry: provider.loadTypes,
        builder: (_) => provider.types.isEmpty
            ? EmptyState(
                icon: Icons.card_giftcard_rounded,
                message: GiftStrings.emptyCatalog,
              )
            : RefreshIndicator(
                onRefresh: provider.loadTypes,
                child: ListView(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  children: [
                    Text(
                      GiftStrings.typesCount(provider.types.length),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < provider.types.length; i++) ...[
                            if (i > 0) const Divider(),
                            ListTile(
                              contentPadding:
                                  const EdgeInsetsDirectional.symmetric(
                                    horizontal: AppSpacing.lg,
                                    vertical: AppSpacing.sm,
                                  ),
                              leading: GiftIcon(
                                name: provider.types[i].name,
                                size: 44,
                              ),
                              title: Text(
                                DataLabels.gift(provider.types[i].name),
                              ),
                              subtitle: Text(
                                GiftStrings.givenTimes(
                                  provider.types[i].timesGiven,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _NewGiftDialog extends StatefulWidget {
  const _NewGiftDialog();

  @override
  State<_NewGiftDialog> createState() => _NewGiftDialogState();
}

class _NewGiftDialogState extends State<_NewGiftDialog> {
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
      title: Text(GiftStrings.newGift),
      content: Form(
        key: _formKey,
        child: AppTextField(
          label: GiftStrings.giftName,
          hint: GiftStrings.giftNameHint,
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
          child: Text(GiftStrings.add),
        ),
      ],
    );
  }
}
