import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/attendance_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/classroom_repository.dart';
import 'data/repositories/dashboard_repository.dart';
import 'data/repositories/gift_repository.dart';
import 'data/repositories/lookup_repository.dart';
import 'data/repositories/memorization_repository.dart';
import 'data/repositories/report_repository.dart';
import 'data/repositories/student_repository.dart';
import 'providers/attendance_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/classroom_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/gift_provider.dart';
import 'providers/language_provider.dart';
import 'providers/lookup_provider.dart';
import 'providers/memorization_provider.dart';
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
    required this.language,
  });

  final TokenStorage storage;
  final ApiClient api;
  final LanguageProvider language;

  @override
  State<NoorApp> createState() => _NoorAppState();
}

/// Per-user state. A fresh set is made whenever the signed-in user changes,
/// so nothing cached for one account is shown to the next.
class _UserProviders {
  _UserProviders(ApiClient api)
    : dashboard = DashboardProvider(DashboardRepository(api)),
      classrooms = ClassroomProvider(ClassroomRepository(api)),
      lookups = LookupProvider(LookupRepository(api)),
      attendance = AttendanceProvider(AttendanceRepository(api)),
      reports = ReportProvider(ReportRepository(api)),
      students = StudentProvider(StudentRepository(api)),
      memorization = MemorizationProvider(MemorizationRepository(api)),
      history = StudentHistoryProvider(AttendanceRepository(api)),
      gifts = GiftProvider(GiftRepository(api));

  final DashboardProvider dashboard;
  final ClassroomProvider classrooms;
  final LookupProvider lookups;
  final AttendanceProvider attendance;
  final ReportProvider reports;
  final StudentProvider students;
  final MemorizationProvider memorization;
  final StudentHistoryProvider history;
  final GiftProvider gifts;

  List<ChangeNotifier> get all => [
    dashboard,
    classrooms,
    lookups,
    attendance,
    reports,
    students,
    memorization,
    history,
    gifts,
  ];

  void dispose() {
    for (final provider in all) {
      provider.dispose();
    }
  }
}

class _NoorAppState extends State<NoorApp> {
  late final AuthProvider _auth;
  late final ThemeProvider _theme;
  late final GoRouter _router;
  late _UserProviders _user;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _auth = AuthProvider(AuthRepository(widget.api, widget.storage))..restore();
    widget.api.onUnauthorized = _auth.onUnauthorized;
    _theme = ThemeProvider(widget.storage)..load();
    _user = _UserProviders(widget.api);
    _router = buildRouter(_auth);
    _auth.addListener(_onAuthChanged);
    widget.language.addListener(_onLanguageChanged);
  }

  /// Text comes from getters that read the current language, so every widget
  /// is rebuilt once when it changes, not only the ones that use the theme.
  void _onLanguageChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      void rebuild(Element element) {
        element.markNeedsBuild();
        element.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    });
  }

  void _onAuthChanged() {
    final id = _auth.user?.id;
    if (id == _userId) return;
    _userId = id;
    final old = _user;
    setState(() => _user = _UserProviders(widget.api));
    // Widgets still listen to the old set until this frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    widget.language.removeListener(_onLanguageChanged);
    _user.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = _user;
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: widget.api),
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _theme),
        ChangeNotifierProvider.value(value: widget.language),
        ChangeNotifierProvider.value(value: u.dashboard),
        ChangeNotifierProvider.value(value: u.classrooms),
        ChangeNotifierProvider.value(value: u.lookups),
        ChangeNotifierProvider.value(value: u.attendance),
        ChangeNotifierProvider.value(value: u.reports),
        ChangeNotifierProvider.value(value: u.students),
        ChangeNotifierProvider.value(value: u.memorization),
        ChangeNotifierProvider.value(value: u.history),
        ChangeNotifierProvider.value(value: u.gifts),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (_, theme, language, _) => MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          locale: Locale(language.language.name),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
          routerConfig: _router,
        ),
      ),
    );
  }
}
