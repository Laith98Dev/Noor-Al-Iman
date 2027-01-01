import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/constants/notification_strings.dart';
import 'core/network/api_client.dart';
import 'core/notifications/phone_notifier.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'data/models/notification_item.dart';
import 'data/repositories/attendance_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/classroom_repository.dart';
import 'data/repositories/dashboard_repository.dart';
import 'data/repositories/gift_repository.dart';
import 'data/repositories/lookup_repository.dart';
import 'data/repositories/memorization_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/report_repository.dart';
import 'data/repositories/student_repository.dart';
import 'providers/attendance_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/classroom_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/gift_provider.dart';
import 'providers/lookup_provider.dart';
import 'providers/memorization_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/report_provider.dart';
import 'providers/student_history_provider.dart';
import 'providers/student_provider.dart';
import 'providers/theme_provider.dart';

/// Composition root: creates the shared services once and registers every provider.
class NoorApp extends StatefulWidget {
  const NoorApp({
    super.key,
    required this.storage,
    required this.api,
    required this.phone,
  });

  final TokenStorage storage;
  final ApiClient api;
  final PhoneNotifier phone;

  @override
  State<NoorApp> createState() => _NoorAppState();
}

class _NoorAppState extends State<NoorApp> {
  late final AuthProvider _auth;
  late final ThemeProvider _theme;
  late final DashboardProvider _dashboard;
  late final NotificationProvider _notifications;
  late final GoRouter _router;
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _auth = AuthProvider(AuthRepository(widget.api, widget.storage))..restore();
    widget.api.onUnauthorized = _auth.onUnauthorized;
    _theme = ThemeProvider(widget.storage)..load();
    _dashboard = DashboardProvider(DashboardRepository(widget.api));
    _router = buildRouter(_auth);
    _notifications = NotificationProvider(
      NotificationRepository(widget.api),
      widget.phone,
    )..onPush = _showPush;
    _auth.addListener(_syncNotifications);
  }

  /// Checks for messages only while someone is signed in.
  void _syncNotifications() {
    final signedIn = _auth.status == AuthStatus.authenticated;
    if (signedIn && !_notifications.isRunning) {
      _notifications.start();
    } else if (!signedIn && _notifications.isRunning) {
      _notifications.reset();
    }
  }

  void _showPush(NotificationItem item) {
    _messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text('${item.title}: ${item.body}'),
        action: SnackBarAction(
          label: NotificationStrings.bellTooltip,
          onPressed: () => _router.push(Routes.notifications),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _auth.removeListener(_syncNotifications);
    _notifications.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: widget.api),
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _theme),
        ChangeNotifierProvider.value(value: _dashboard),
        ChangeNotifierProvider.value(value: _notifications),
        ChangeNotifierProvider(
          create: (_) => ClassroomProvider(ClassroomRepository(widget.api)),
        ),
        ChangeNotifierProvider(
          create: (_) => LookupProvider(LookupRepository(widget.api)),
        ),
        ChangeNotifierProvider(
          create: (_) => AttendanceProvider(AttendanceRepository(widget.api)),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportProvider(ReportRepository(widget.api)),
        ),
        ChangeNotifierProvider(
          create: (_) => StudentProvider(StudentRepository(widget.api)),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              MemorizationProvider(MemorizationRepository(widget.api)),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              StudentHistoryProvider(AttendanceRepository(widget.api)),
        ),
        ChangeNotifierProvider(
          create: (_) => GiftProvider(GiftRepository(widget.api)),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (_, theme, _) => MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _messenger,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
          routerConfig: _router,
        ),
      ),
    );
  }
}
