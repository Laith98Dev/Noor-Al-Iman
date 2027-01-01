import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/data_labels.dart';
import '../../../core/constants/history_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/memorization_record.dart';
import '../../../providers/memorization_provider.dart';
import '../../../widgets/async_body.dart';
import '../../../widgets/empty_state.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key, required this.studentId});

  final int studentId;

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() =>
      context.read<MemorizationProvider>().load(widget.studentId);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MemorizationProvider>();
    final records = provider.records
        .where((r) => r.studentId == widget.studentId)
        .toList();

    return AsyncBody(
      isLoading: provider.isLoading,
      errorMessage: provider.errorMessage,
      hasData: records.isNotEmpty,
      onRetry: _load,
      builder: (_) => records.isEmpty
          ? EmptyState(
              icon: Icons.menu_book_outlined,
              message: HistoryStrings.noProgress,
            )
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
                        for (var i = 0; i < records.length; i++) ...[
                          if (i > 0) const Divider(),
                          _RecordRow(record: records[i]),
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

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});

  final MemorizationRecord record;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 10,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
              ),
              child: Icon(
                Icons.menu_book_outlined,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    HistoryStrings.surah(DataLabels.surah(record.surahName)),
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    '${HistoryStrings.verses(record.fromVerse, record.toVerse)} · '
                    '${AppDates.shortFromApi(record.date)}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (record.evaluation != null)
              EvaluationChip(evaluation: record.evaluation!),
          ],
        ),
      ),
    );
  }
}

/// Evaluation pill in the design colours: Excellent gold, Very good green,
/// Good grey, Weak amber.
class EvaluationChip extends StatelessWidget {
  const EvaluationChip({super.key, required this.evaluation});

  final String evaluation;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (evaluation) {
      'Excellent' => (t.goldContainer, t.onGoldContainer),
      'Very good' => (scheme.primaryContainer, scheme.onPrimaryContainer),
      'Weak' => (t.warningContainer, t.warningText),
      _ => (t.surface2, scheme.onSurfaceVariant),
    };
    return Container(
      height: 24,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      alignment: AlignmentDirectional.center,
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Text(
        DataLabels.evaluation(evaluation),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
