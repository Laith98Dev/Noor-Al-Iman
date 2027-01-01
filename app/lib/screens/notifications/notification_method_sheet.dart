import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/notification_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/notification_item.dart';
import '../../providers/notification_provider.dart';
import 'widgets/channel_visual.dart';

Future<void> showNotificationMethodSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _MethodSheet(),
    );

class _MethodSheet extends StatelessWidget {
  const _MethodSheet();

  Future<void> _pick(BuildContext context, NotificationChannel channel) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final error = await context.read<NotificationProvider>().setChannel(
      channel,
    );
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? NotificationStrings.methodSaved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xl,
              ),
              child: Text(
                NotificationStrings.methodTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final channel in NotificationChannel.values)
              ListTile(
                enabled: !provider.isSavingChannel,
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                leading: ChannelIcon(channel: channel),
                title: Text(channel.label),
                subtitle: Text(channel.hint),
                trailing: provider.channel == channel
                    ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                    : null,
                onTap: () => _pick(context, channel),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                0,
              ),
              child: Text(
                NotificationStrings.simulationNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
