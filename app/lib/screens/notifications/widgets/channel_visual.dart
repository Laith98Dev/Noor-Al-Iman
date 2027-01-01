import 'package:material_ui/material_ui.dart';

import '../../../core/constants/notification_strings.dart';
import '../../../data/models/notification_item.dart';

/// Icon, label and hint for each notification channel.
extension ChannelVisual on NotificationChannel {
  IconData get icon => switch (this) {
    NotificationChannel.email => Icons.mail_outline_rounded,
    NotificationChannel.sms => Icons.sms_outlined,
    NotificationChannel.push => Icons.notifications_active_outlined,
  };

  String get label => switch (this) {
    NotificationChannel.email => NotificationStrings.email,
    NotificationChannel.sms => NotificationStrings.sms,
    NotificationChannel.push => NotificationStrings.push,
  };

  String get hint => switch (this) {
    NotificationChannel.email => NotificationStrings.emailHint,
    NotificationChannel.sms => NotificationStrings.smsHint,
    NotificationChannel.push => NotificationStrings.pushHint,
  };
}

extension AudienceLabel on Audience {
  String get label => switch (this) {
    Audience.all => NotificationStrings.audienceAll,
    Audience.teachers => NotificationStrings.audienceTeachers,
    Audience.supervisors => NotificationStrings.audienceSupervisors,
  };
}

/// Round tinted icon for a channel.
class ChannelIcon extends StatelessWidget {
  const ChannelIcon({super.key, required this.channel, this.size = 40});

  final NotificationChannel channel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        channel.icon,
        size: size * 0.5,
        color: scheme.onPrimaryContainer,
      ),
    );
  }
}
