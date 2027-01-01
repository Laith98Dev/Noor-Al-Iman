import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/notification_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/notification_item.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import 'widgets/channel_visual.dart';

/// Admin only: every announcement sent, with how it was delivered.
class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<NotificationProvider>().loadAnnouncements(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text(NotificationStrings.announcements)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.announcementNew),
        icon: const Icon(Icons.campaign_outlined),
        label: const Text(NotificationStrings.newAnnouncement),
      ),
      body: AsyncBody(
        isLoading: provider.isLoadingAnnouncements,
        errorMessage: provider.announcementsError,
        hasData: provider.announcements.isNotEmpty,
        onRetry: provider.loadAnnouncements,
        builder: (_) => provider.announcements.isEmpty
            ? const EmptyState(
                icon: Icons.campaign_outlined,
                message: NotificationStrings.emptyAnnouncements,
              )
            : RefreshIndicator(
                onRefresh: provider.loadAnnouncements,
                child: ListView.separated(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    96,
                  ),
                  itemCount: provider.announcements.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) =>
                      _AnnouncementCard(item: provider.announcements[i]),
                ),
              ),
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.item});

  final Announcement item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final d = item.delivery;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(item.title, style: textTheme.titleMedium)),
                Chip(
                  label: Text(item.audience.label),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(item.body, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${NotificationStrings.sentTo(d.total)} · '
              '${NotificationStrings.byChannel(d.email, d.sms, d.push)}',
              style: textTheme.bodySmall,
            ),
            if (d.failed > 0)
              Text(
                NotificationStrings.failedCount(d.failed),
                style: textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${AppDates.relativeFromApi(item.createdAt)} · '
              '${NotificationStrings.fromAdmin(item.createdBy)} · '
              '${NotificationStrings.readCount(d.read, d.total)}',
              style: textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
