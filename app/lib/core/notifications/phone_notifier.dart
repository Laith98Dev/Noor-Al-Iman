import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants/app_strings.dart';

/// Shows a message as a system notification. An interface so tests can use a fake.
abstract class PhoneNotifier {
  Future<void> init();

  /// Asks for permission. On the web this must follow a button press.
  Future<void> requestPermission();

  Future<void> show(int id, String title, String body);
}

/// Real notifications on Android, Windows and the browser, without Firebase.
class LocalPhoneNotifier implements PhoneNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'announcements',
      'Announcements',
      channelDescription: 'Announcements from the center',
      importance: Importance.high,
      priority: Priority.high,
    ),
    windows: WindowsNotificationDetails(),
    web: WebNotificationDetails(),
  );

  @override
  Future<void> init() async {
    if (_ready) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          windows: WindowsInitializationSettings(
            appName: AppStrings.appName,
            appUserModelId: 'Laith98Dev.NoorAlIman',
            guid: '732a4369-2b35-46bb-a76c-88dcdc788cd9',
          ),
          web: WebInitializationSettings(),
        ),
      );
      _ready = true;
      if (!kIsWeb) await requestPermission();
    } catch (e) {
      debugPrint('Phone notifications are not available: $e');
    }
  }

  @override
  Future<void> requestPermission() async {
    try {
      if (kIsWeb) {
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        if (web != null &&
            web.permissionStatus != WebNotificationPermission.granted) {
          await web.requestNotificationsPermission();
        }
        return;
      }
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  @override
  Future<void> show(int id, String title, String body) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('Could not show notification: $e');
    }
  }
}
