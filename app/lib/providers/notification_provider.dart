import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../core/notifications/phone_notifier.dart';
import '../data/models/notification_item.dart';
import '../data/repositories/notification_repository.dart';

/// Inbox, notification method, announcements, and the check for new push messages.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(
    this._repo,
    this._phone, {
    this.pollEvery = const Duration(seconds: 20),
  });

  final NotificationRepository _repo;
  final PhoneNotifier _phone;
  final Duration pollEvery;

  /// Called for every new push message, so the app can show it in a popup too.
  void Function(NotificationItem item)? onPush;

  List<NotificationItem> inbox = [];
  bool isLoading = false;
  String? errorMessage;

  NotificationChannel? channel;
  bool isSavingChannel = false;

  List<Announcement> announcements = [];
  bool isLoadingAnnouncements = false;
  String? announcementsError;

  bool isSending = false;
  Map<String, String> fieldErrors = {};

  Timer? _timer;
  bool _checking = false;

  int get unread => inbox.where((n) => !n.isRead).length;
  bool get isRunning => _timer != null;

  /// Starts checking for new messages. Called after login.
  void start() {
    stop();
    unawaited(_phone.init());
    unawaited(loadPreference());
    unawaited(checkNow());
    _timer = Timer.periodic(pollEvery, (_) => checkNow());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Clears everything after logout.
  void reset() {
    stop();
    inbox = [];
    channel = null;
    announcements = [];
    errorMessage = null;
    notifyListeners();
  }

  /// Shows waiting push messages on the phone, then refreshes the inbox.
  Future<void> checkNow() async {
    if (_checking) return;
    _checking = true;
    try {
      final fresh = await _repo.takePush();
      for (final item in fresh) {
        await _phone.show(item.id, item.title, item.body);
        onPush?.call(item);
      }
      inbox = await _repo.inbox();
      errorMessage = null;
      notifyListeners();
    } on ApiException {
      // A failed background check is retried on the next tick.
    } finally {
      _checking = false;
    }
  }

  Future<void> loadInbox() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      inbox = await _repo.inbox();
    } on ApiException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markRead(NotificationItem item) async {
    if (item.isRead) return;
    _setRead((n) => n.id == item.id);
    try {
      await _repo.markRead(item.id);
    } on ApiException {
      // The next refresh shows the real state.
    }
  }

  Future<void> markAllRead() async {
    _setRead((_) => true);
    try {
      await _repo.markAllRead();
    } on ApiException {
      // The next refresh shows the real state.
    }
  }

  void _setRead(bool Function(NotificationItem) test) {
    inbox = [for (final n in inbox) test(n) ? n.copyWith(isRead: true) : n];
    notifyListeners();
  }

  Future<void> loadPreference() async {
    try {
      channel = await _repo.preference();
      notifyListeners();
    } on ApiException {
      // The profile row shows nothing until it loads.
    }
  }

  /// Returns null on success, or the error message.
  Future<String?> setChannel(NotificationChannel value) async {
    isSavingChannel = true;
    notifyListeners();
    try {
      channel = await _repo.setPreference(value);
      if (value == NotificationChannel.push) await _phone.requestPermission();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      isSavingChannel = false;
      notifyListeners();
    }
  }

  Future<void> loadAnnouncements() async {
    isLoadingAnnouncements = true;
    announcementsError = null;
    notifyListeners();
    try {
      announcements = await _repo.announcements();
    } on ApiException catch (e) {
      announcementsError = e.message;
    } finally {
      isLoadingAnnouncements = false;
      notifyListeners();
    }
  }

  /// Sends an announcement. Returns it on success; on failure returns null
  /// and fills [fieldErrors] or [announcementsError].
  Future<Announcement?> send({
    required String title,
    required String body,
    required Audience audience,
  }) async {
    isSending = true;
    fieldErrors = {};
    announcementsError = null;
    notifyListeners();
    try {
      final sent = await _repo.send(
        title: title,
        body: body,
        audience: audience,
      );
      announcements = [sent, ...announcements];
      return sent;
    } on ApiException catch (e) {
      fieldErrors = e.fields;
      announcementsError = e.message;
      return null;
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
