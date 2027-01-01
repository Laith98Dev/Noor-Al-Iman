import '../../core/network/api_client.dart';
import '../models/notification_item.dart';

class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  List<NotificationItem> _items(dynamic data) => (data as List)
      .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
      .toList();

  Future<List<NotificationItem>> inbox() async =>
      _items(await _api.get('/notifications'));

  /// Push messages waiting for this device. The API marks them delivered.
  Future<List<NotificationItem>> takePush() async =>
      _items(await _api.get('/notifications/push'));

  Future<void> markRead(int id) => _api.post('/notifications/$id/read');

  Future<void> markAllRead() => _api.post('/notifications/read-all');

  Future<NotificationChannel> preference() async =>
      NotificationChannel.fromString(
        (await _api.get('/notifications/preference'))['channel'],
      );

  Future<NotificationChannel> setPreference(
    NotificationChannel channel,
  ) async => NotificationChannel.fromString(
    (await _api.put(
      '/notifications/preference',
      body: {'channel': channel.name},
    ))['channel'],
  );

  Future<List<Announcement>> announcements() async =>
      (await _api.get('/announcements') as List)
          .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<Announcement> send({
    required String title,
    required String body,
    required Audience audience,
  }) async => Announcement.fromJson(
    await _api.post(
      '/announcements',
      body: {'title': title, 'body': body, 'audience': audience.name},
    ) as Map<String, dynamic>,
  );
}
