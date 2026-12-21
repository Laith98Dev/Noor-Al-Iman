import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/dashboard_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/async_body.dart';
import '../../widgets/hero_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/pressable.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<DashboardProvider>().load(UserRole.admin),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DashboardProvider>();
    final user = context.watch<AuthProvider>().user!;
    final d = p.adminDashboard;
    return Scaffold(
      body: AsyncBody(
        isLoading: p.isLoading,
        errorMessage: p.errorMessage,
        hasData: d != null,
        onRetry: () => p.load(UserRole.admin),
        builder: (_) => RefreshIndicator(
          onRefresh: () => p.load(UserRole.admin),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              HeroHeader(
                greeting: DashboardStrings.greeting,
                name: user.firstName,
                initials: user.initials,
                onAvatarTap: () => context.go(Routes.profile),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            value: '${d?.students ?? '-'}',
                            label: DashboardStrings.students,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: StatCard(
                            value: '${d?.classrooms ?? '-'}',
                            label: DashboardStrings.classrooms,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: StatCard(
                            value: d?.attendanceRateMonth == null
                                ? '-'
                                : '${(d!.attendanceRateMonth! * 100).round()}%',
                            label: DashboardStrings.attendance,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ShortcutGrid(
                      students: d?.students,
                      classrooms: d?.classrooms,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutGrid extends StatelessWidget {
  const _ShortcutGrid({required this.students, required this.classrooms});

  final int? students;
  final int? classrooms;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        DashboardStrings.students,
        DashboardStrings.registered(students ?? 0),
        Icons.groups_rounded,
        Routes.students,
        true,
      ),
      (
        DashboardStrings.classrooms,
        DashboardStrings.active(classrooms ?? 0),
        Icons.school_rounded,
        Routes.classrooms,
        true,
      ),
      (
        DashboardStrings.curricula,
        DashboardStrings.curriculaHint,
        Icons.auto_stories_rounded,
        Routes.curricula,
        false,
      ),
      (
        DashboardStrings.giftCatalog,
        DashboardStrings.giftsHint,
        Icons.redeem_rounded,
        Routes.gifts,
        false,
      ),
      (
        DashboardStrings.reports,
        DashboardStrings.reportsHint,
        Icons.insights_rounded,
        Routes.reports,
        true,
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.6,
      children: [
        for (final (title, subtitle, icon, route, isTab) in items)
          _ShortcutCard(
            title: title,
            subtitle: subtitle,
            icon: icon,
            onTap: () => isTab ? context.go(route) : context.push(route),
          ),
      ],
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Pressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                  ),
                  child: Icon(icon, color: scheme.onPrimaryContainer),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(height: 1.25),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
