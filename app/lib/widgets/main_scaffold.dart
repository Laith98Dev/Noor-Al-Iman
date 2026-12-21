import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/router/routes.dart';
import '../data/models/app_user.dart';
import '../providers/auth_provider.dart';

class _Tab {
  const _Tab(this.path, this.label, this.icon);

  final String path;
  final String label;
  final IconData icon;
}

/// Bottom navigation shell. Tabs depend on the role (see SCREENS.md, Navigation).
class MainScaffold extends StatelessWidget {
  const MainScaffold({super.key, required this.child});

  final Widget child;

  static List<_Tab> _tabsFor(UserRole role) => [
    _Tab(role.homePath, AppStrings.tabHome, Icons.home_rounded),
    const _Tab(
      Routes.students,
      AppStrings.tabStudents,
      Icons.people_alt_rounded,
    ),
    if (role != UserRole.teacher) ...const [
      _Tab(Routes.classrooms, AppStrings.tabClasses, Icons.school_rounded),
      _Tab(Routes.reports, AppStrings.tabReports, Icons.auto_graph_rounded),
    ],
    const _Tab(
      Routes.profile,
      AppStrings.tabProfile,
      Icons.account_circle_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().role ?? UserRole.teacher;
    final tabs = _tabsFor(role);
    final location = GoRouterState.of(context).uri.path;
    final index = tabs.indexWhere((t) => location.startsWith(t.path));

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).colorScheme.outline),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: index < 0 ? 0 : index,
          onDestinationSelected: (i) => context.go(tabs[i].path),
          destinations: [
            for (final tab in tabs)
              NavigationDestination(icon: Icon(tab.icon), label: tab.label),
          ],
        ),
      ),
    );
  }
}
