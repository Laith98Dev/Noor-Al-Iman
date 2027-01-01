import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/notification_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/app_user.dart';
import '../../data/models/notification_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/empty_state.dart';
import 'widgets/channel_visual.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<NotificationProvider>().loadInbox(),
    );
  }

  void _open(NotificationItem item) {
    context.read<NotificationProvider>().markRead(item);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _DetailSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final isAdmin = context.watch<AuthProvider>().role == UserRole.admin;
    return Scaffold(
      appBar: AppBar(
        title: const Text(NotificationStrings.inbox),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: NotificationStrings.announcements,
              onPressed: () => context.push(Routes.announcements),
              icon: const Icon(Icons.campaign_outlined),
            ),
          if (provider.unread > 0)
            IconButton(
              tooltip: NotificationStrings.markAllRead,
              onPressed: provider.markAllRead,
              icon: const Icon(Icons.done_all_rounded),
            ),
        ],
      ),
      body: AsyncBody(
        isLoading: provider.isLoading,
        errorMessage: provider.errorMessage,
        hasData: provider.inbox.isNotEmpty,
        onRetry: provider.loadInbox,
        builder: (_) => provider.inbox.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none_rounded,
                message: NotificationStrings.emptyInbox,
              )
            : RefreshIndicator(
                onRefresh: provider.checkNow,
                child: ListView.separated(
                  padding: const EdgeInsetsDirectional.symmetric(
                    vertical: AppSpacing.sm,
                  ),
                  itemCount: provider.inbox.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) => _InboxTile(
                    item: provider.inbox[i],
                    onTap: () => _open(provider.inbox[i]),
                  ),
                ),
              ),
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: ChannelIcon(channel: item.channel),
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.titleMedium?.copyWith(
          fontWeight: item.isRead ? FontWeight.w400 : FontWeight.w600,
        ),
      ),
      subtitle: Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            AppDates.relativeFromApi(item.sentAt),
            style: textTheme.labelSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          if (!item.isRead)
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.item});

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title, style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(AppDates.dayFromApi(item.sentAt), style: textTheme.labelSmall),
            const SizedBox(height: AppSpacing.lg),
            Text(item.body, style: textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Icon(item.channel.icon, size: 18, color: scheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    item.isFailed
                        ? NotificationStrings.failed
                        : NotificationStrings.deliveredBy(
                            item.channel.label,
                            item.destination,
                            item.isSimulated,
                          ),
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
