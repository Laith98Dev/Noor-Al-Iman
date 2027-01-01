import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/notification_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/notification_item.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/field_label.dart';
import '../../widgets/segmented_picker.dart';
import 'widgets/channel_visual.dart';

/// Admin only: write an announcement and send it to an audience.
class AnnouncementFormScreen extends StatefulWidget {
  const AnnouncementFormScreen({super.key});

  @override
  State<AnnouncementFormScreen> createState() => _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState extends State<AnnouncementFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  Audience _audience = Audience.all;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  static String? _length(String? value, int min, int max, String message) {
    final length = value?.trim().length ?? 0;
    return length < min || length > max ? message : null;
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final provider = context.read<NotificationProvider>();
    final sent = await provider.send(
      title: _title.text.trim(),
      body: _body.text.trim(),
      audience: _audience,
    );
    if (!mounted) return;
    if (sent == null) {
      if (provider.fieldErrors.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.announcementsError ?? '')),
        );
      }
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => _SentDialog(summary: sent.delivery),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text(NotificationStrings.newAnnouncement)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            AppTextField(
              label: NotificationStrings.title,
              hint: NotificationStrings.titleHint,
              controller: _title,
              maxLength: 100,
              errorText: provider.fieldErrors['title'],
              validator: (v) =>
                  _length(v, 3, 100, NotificationStrings.titleLength),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: NotificationStrings.message,
              hint: NotificationStrings.messageHint,
              controller: _body,
              maxLines: 5,
              maxLength: 1000,
              errorText: provider.fieldErrors['body'],
              validator: (v) =>
                  _length(v, 3, 1000, NotificationStrings.messageLength),
            ),
            const SizedBox(height: AppSpacing.lg),
            const FieldLabel(NotificationStrings.sendTo),
            const SizedBox(height: 6),
            SegmentedPicker<Audience>(
              options: [for (final a in Audience.values) (a, a.label)],
              value: _audience,
              onChanged: (a) => setState(() => _audience = a),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: NotificationStrings.send,
              icon: Icons.send_rounded,
              isLoading: provider.isSending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}

class _SentDialog extends StatelessWidget {
  const _SentDialog({required this.summary});

  final DeliverySummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      icon: Icon(Icons.check_circle_rounded, color: scheme.primary, size: 40),
      title: const Text(NotificationStrings.sentTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(NotificationStrings.sentTo(summary.total)),
          const SizedBox(height: AppSpacing.md),
          for (final channel in NotificationChannel.values)
            ListTile(
              dense: true,
              contentPadding: EdgeInsetsDirectional.zero,
              leading: ChannelIcon(channel: channel, size: 32),
              title: Text(channel.label),
              trailing: Text(
                '${switch (channel) {
                  NotificationChannel.email => summary.email,
                  NotificationChannel.sms => summary.sms,
                  NotificationChannel.push => summary.push,
                }}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          if (summary.failed > 0)
            Text(
              NotificationStrings.failedCount(summary.failed),
              style: TextStyle(color: scheme.error),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            NotificationStrings.simulationNote,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(NotificationStrings.ok),
        ),
      ],
    );
  }
}
