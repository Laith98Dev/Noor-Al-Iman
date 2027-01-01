class NotificationStrings {
  NotificationStrings._();

  static const inbox = 'Notifications';
  static const markAllRead = 'Mark all as read';
  static const emptyInbox = 'No notifications yet.';
  static const bellTooltip = 'Notifications';
  static String unreadCount(int n) => n == 1 ? '1 unread' : '$n unread';

  static const email = 'Email';
  static const sms = 'SMS';
  static const push = 'Push';
  static const emailHint = 'We send it to your email address.';
  static const smsHint = 'We send it as a text message to your phone.';
  static const pushHint = 'It appears as a notification on this device.';

  static const failed = 'Not sent';
  static String deliveredBy(String channel, String? to, bool simulated) {
    final where = to == null || to == 'app' ? '' : ' to $to';
    return 'Sent by $channel$where${simulated ? ' (simulated)' : ''}';
  }

  static const method = 'Notification method';
  static const methodTitle = 'How should we notify you?';
  static const methodSaved = 'Notification method saved';
  static const simulationNote =
      'Email and SMS are simulated: the system records what it would send.';

  static const announcements = 'Announcements';
  static const newAnnouncement = 'New announcement';
  static const emptyAnnouncements = 'No announcements sent yet.';
  static const title = 'Title';
  static const titleHint = 'e.g. Center closed on Thursday';
  static const message = 'Message';
  static const messageHint = 'Write the announcement';
  static const sendTo = 'Send to';
  static const audienceAll = 'Everyone';
  static const audienceTeachers = 'Teachers';
  static const audienceSupervisors = 'Supervisors';
  static const send = 'Send';
  static const sentTitle = 'Announcement sent';
  static const ok = 'OK';
  static String sentTo(int n) =>
      n == 1 ? 'Sent to 1 person' : 'Sent to $n people';
  static String byChannel(int email, int sms, int push) =>
      '$email by email, $sms by SMS, $push by push';
  static String failedCount(int n) =>
      n == 1 ? '1 could not be sent' : '$n could not be sent';
  static String readCount(int read, int total) => '$read of $total read';
  static String fromAdmin(String name) => 'By $name';

  static const titleLength = 'Between 3 and 100 characters';
  static const messageLength = 'Between 3 and 1000 characters';
}
