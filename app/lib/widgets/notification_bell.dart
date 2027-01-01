import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants/notification_strings.dart';
import '../core/router/routes.dart';
import '../providers/notification_provider.dart';

/// Bell with the unread count. Opens the notifications inbox.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationProvider>().unread;
    return IconButton(
      tooltip: NotificationStrings.bellTooltip,
      onPressed: () => context.push(Routes.notifications),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: Icon(Icons.notifications_none_rounded, color: color),
      ),
    );
  }
}
