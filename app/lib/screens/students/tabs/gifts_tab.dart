import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/data_labels.dart';
import '../../../core/constants/gift_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/gift.dart';
import '../../../providers/gift_provider.dart';
import '../../../widgets/async_body.dart';
import '../../../widgets/empty_state.dart';
import '../../gifts/widgets/gift_icon.dart';

class GiftsTab extends StatefulWidget {
  const GiftsTab({super.key, required this.studentId});

  final int studentId;

  @override
  State<GiftsTab> createState() => _GiftsTabState();
}

class _GiftsTabState extends State<GiftsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() =>
      context.read<GiftProvider>().loadStudentGifts(widget.studentId);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GiftProvider>();
    final gifts = provider.giftsOf(widget.studentId);

    return AsyncBody(
      isLoading: provider.loadingStudent == widget.studentId,
      errorMessage: provider.studentError,
      hasData: gifts != null,
      onRetry: _load,
      builder: (_) => gifts!.isEmpty
          ? EmptyState(icon: Icons.redeem_rounded, message: GiftStrings.noGifts)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                children: [
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < gifts.length; i++) ...[
                          if (i > 0) const Divider(),
                          _GiftRow(gift: gifts[i]),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _GiftRow extends StatelessWidget {
  const _GiftRow({required this.gift});

  final GiftEvent gift;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 10,
        ),
        child: Row(
          children: [
            GiftIcon(name: gift.giftName, size: 40),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DataLabels.gift(gift.giftName),
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    '${GiftStrings.givenBy(gift.teacher.name)} · '
                    '${AppDates.shortFromApi(gift.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(Icons.workspace_premium_outlined, color: context.tokens.gold),
          ],
        ),
      ),
    );
  }
}
