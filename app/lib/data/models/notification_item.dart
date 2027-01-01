enum NotificationChannel {
  email,
  sms,
  push;

  static NotificationChannel fromString(String value) =>
      NotificationChannel.values.firstWhere(
        (c) => c.name == value,
        orElse: () => NotificationChannel.push,
      );
}

enum Audience {
  all,
  teachers,
  supervisors;

  static Audience fromString(String value) =>
      Audience.values.firstWhere((a) => a.name == value, orElse: () => all);
}

/// One message delivered to the signed in user, from an announcement or an event.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.announcementId,
    required this.channel,
    required this.status,
    required this.destination,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.isRead,
  });

  final int id;
  final int? announcementId;
  final NotificationChannel channel;
  final String status;
  final String? destination;
  final String title;
  final String body;
  final String sentAt;
  final bool isRead;

  bool get isSimulated => status == 'simulated';
  bool get isFailed => status == 'failed';

  NotificationItem copyWith({bool? isRead}) => NotificationItem(
    id: id,
    announcementId: announcementId,
    channel: channel,
    status: status,
    destination: destination,
    title: title,
    body: body,
    sentAt: sentAt,
    isRead: isRead ?? this.isRead,
  );

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      NotificationItem(
        id: json['id'] as int,
        announcementId: json['announcement_id'] as int?,
        channel: NotificationChannel.fromString(json['channel'] as String),
        status: json['status'] as String,
        destination: json['destination'] as String?,
        title: json['title'] as String,
        body: json['body'] as String,
        sentAt: json['sent_at'] as String,
        isRead: json['is_read'] as bool,
      );
}

class DeliverySummary {
  const DeliverySummary({
    required this.total,
    required this.email,
    required this.sms,
    required this.push,
    required this.failed,
    required this.read,
  });

  final int total;
  final int email;
  final int sms;
  final int push;
  final int failed;
  final int read;

  factory DeliverySummary.fromJson(Map<String, dynamic> json) =>
      DeliverySummary(
        total: json['total'] as int,
        email: json['email'] as int,
        sms: json['sms'] as int,
        push: json['push'] as int,
        failed: json['failed'] as int,
        read: json['read'] as int,
      );
}

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.createdAt,
    required this.createdBy,
    required this.delivery,
  });

  final int id;
  final String title;
  final String body;
  final Audience audience;
  final String createdAt;
  final String createdBy;
  final DeliverySummary delivery;

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
    id: json['id'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
    audience: Audience.fromString(json['audience'] as String),
    createdAt: json['created_at'] as String,
    createdBy: json['created_by'] as String,
    delivery: DeliverySummary.fromJson(
      json['delivery'] as Map<String, dynamic>,
    ),
  );
}
