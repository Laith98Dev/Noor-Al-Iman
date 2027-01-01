import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/data/models/notification_item.dart';

void main() {
  test('reads a notification from the API', () {
    final item = NotificationItem.fromJson({
      'id': 4,
      'announcement_id': null,
      'channel': 'sms',
      'status': 'simulated',
      'destination': '0791234567',
      'title': 'Gift given',
      'body': 'Yahya Mansour gave a Mushaf to Ali.',
      'sent_at': '2026-12-31 10:00:00',
      'is_read': false,
    });

    expect(item.channel, NotificationChannel.sms);
    expect(item.isSimulated, isTrue);
    expect(item.announcementId, isNull);
    expect(item.copyWith(isRead: true).isRead, isTrue);
  });

  test('reads an announcement with its delivery summary', () {
    final a = Announcement.fromJson({
      'id': 2,
      'title': 'Eid holiday',
      'body': 'Closed on Thursday.',
      'audience': 'supervisors',
      'created_at': '2026-12-31 10:00:00',
      'created_by': 'Omar Khalil',
      'delivery': {
        'total': 2,
        'email': 1,
        'sms': 0,
        'push': 1,
        'failed': 0,
        'read': 1,
      },
    });

    expect(a.audience, Audience.supervisors);
    expect(a.delivery.total, 2);
    expect(a.delivery.read, 1);
  });

  test('unknown channel falls back to push', () {
    expect(NotificationChannel.fromString('fax'), NotificationChannel.push);
  });
}
