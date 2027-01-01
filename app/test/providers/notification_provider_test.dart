import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/core/notifications/phone_notifier.dart';
import 'package:noor_al_iman/data/models/notification_item.dart';
import 'package:noor_al_iman/data/repositories/notification_repository.dart';
import 'package:noor_al_iman/providers/notification_provider.dart';

class _MockRepo extends Mock implements NotificationRepository {}

class _FakePhone implements PhoneNotifier {
  final shown = <String>[];
  int permissionRequests = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> requestPermission() async => permissionRequests++;

  @override
  Future<void> show(int id, String title, String body) async =>
      shown.add(title);
}

NotificationItem _item(
  int id, {
  bool read = false,
  NotificationChannel channel = NotificationChannel.push,
}) => NotificationItem(
  id: id,
  announcementId: 1,
  channel: channel,
  status: 'queued',
  destination: 'app',
  title: 'Notice $id',
  body: 'Body $id',
  sentAt: '2026-12-31 10:00:00',
  isRead: read,
);

void main() {
  late _MockRepo repo;
  late _FakePhone phone;
  late NotificationProvider provider;

  setUp(() {
    repo = _MockRepo();
    phone = _FakePhone();
    provider = NotificationProvider(repo, phone);
  });

  tearDown(() => provider.dispose());

  test('counts unread messages in the inbox', () async {
    when(() => repo.inbox())
        .thenAnswer((_) async => [_item(1), _item(2, read: true), _item(3)]);

    await provider.loadInbox();

    expect(provider.unread, 2);
    expect(provider.isLoading, isFalse);
  });

  test('marking one as read lowers the count and calls the API', () async {
    when(() => repo.inbox()).thenAnswer((_) async => [_item(1), _item(2)]);
    when(() => repo.markRead(1)).thenAnswer((_) async {});
    await provider.loadInbox();

    await provider.markRead(provider.inbox.first);

    expect(provider.unread, 1);
    verify(() => repo.markRead(1)).called(1);
  });

  test('new push messages are shown on the phone and in the app', () async {
    final popups = <String>[];
    provider.onPush = (item) => popups.add(item.title);
    when(() => repo.takePush()).thenAnswer((_) async => [_item(5)]);
    when(() => repo.inbox()).thenAnswer((_) async => [_item(5)]);

    await provider.checkNow();

    expect(phone.shown, ['Notice 5']);
    expect(popups, ['Notice 5']);
    expect(provider.unread, 1);
  });

  test('a failed check keeps the old inbox', () async {
    when(() => repo.inbox()).thenAnswer((_) async => [_item(1)]);
    await provider.loadInbox();
    when(() => repo.takePush()).thenThrow(
      ApiException(code: 'NO_CONNECTION', message: 'No internet connection'),
    );

    await provider.checkNow();

    expect(provider.inbox, hasLength(1));
    expect(phone.shown, isEmpty);
  });

  test('choosing push saves it and asks for permission', () async {
    when(() => repo.setPreference(NotificationChannel.push))
        .thenAnswer((_) async => NotificationChannel.push);

    final error = await provider.setChannel(NotificationChannel.push);

    expect(error, isNull);
    expect(provider.channel, NotificationChannel.push);
    expect(phone.permissionRequests, 1);
  });

  test('choosing SMS does not ask for phone permission', () async {
    when(() => repo.setPreference(NotificationChannel.sms))
        .thenAnswer((_) async => NotificationChannel.sms);

    await provider.setChannel(NotificationChannel.sms);

    expect(provider.channel, NotificationChannel.sms);
    expect(phone.permissionRequests, 0);
  });

  test('sending an announcement adds it first', () async {
    const sent = Announcement(
      id: 9,
      title: 'Eid holiday',
      body: 'Closed on Thursday.',
      audience: Audience.teachers,
      createdAt: '2026-12-31 10:00:00',
      createdBy: 'Omar Khalil',
      delivery: DeliverySummary(
        total: 3,
        email: 0,
        sms: 1,
        push: 2,
        failed: 0,
        read: 0,
      ),
    );
    when(
      () => repo.send(
        title: 'Eid holiday',
        body: 'Closed on Thursday.',
        audience: Audience.teachers,
      ),
    ).thenAnswer((_) async => sent);

    final result = await provider.send(
      title: 'Eid holiday',
      body: 'Closed on Thursday.',
      audience: Audience.teachers,
    );

    expect(result?.delivery.sms, 1);
    expect(provider.announcements.first.id, 9);
    expect(provider.isSending, isFalse);
  });

  test('field errors from the API are kept for the form', () async {
    when(() => repo.send(title: 'Hi', body: 'x', audience: Audience.all))
        .thenThrow(
          ApiException(
            code: 'VALIDATION_FAILED',
            message: 'Please check the highlighted fields.',
            statusCode: 422,
            fields: const {'title': 'Must be at least 3 characters.'},
          ),
        );

    final result = await provider.send(
      title: 'Hi',
      body: 'x',
      audience: Audience.all,
    );

    expect(result, isNull);
    expect(provider.fieldErrors['title'], 'Must be at least 3 characters.');
  });
}
