import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import 'app_logo.dart';
import 'geo_pattern.dart';
import 'notification_bell.dart';

/// Green greeting header used on the admin and supervisor home screens.
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    super.key,
    required this.greeting,
    required this.name,
    required this.initials,
    this.onAvatarTap,
  });

  final String greeting;
  final String name;
  final String initials;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final onHero = tokens.onHero;
    return ColoredBox(
      color: tokens.hero,
      child: GeoPattern(
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xs,
            MediaQuery.paddingOf(context).top + AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: AppSpacing.appBarHeight,
                child: Row(
                  children: [
                    const SizedBox(width: AppSpacing.md),
                    const AppLogo(size: 28),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        AppStrings.appName,
                        style: textTheme.titleLarge?.copyWith(color: onHero),
                      ),
                    ),
                    NotificationBell(color: onHero),
                    IconButton(
                      onPressed: onAvatarTap,
                      icon: CircleAvatar(
                        radius: 18,
                        backgroundColor: tokens.gold,
                        child: Text(
                          initials,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: textTheme.bodyMedium?.copyWith(
                        color: onHero.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      style: textTheme.headlineSmall?.copyWith(color: onHero),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppDates.long(AppDates.today()),
                      style: textTheme.labelSmall?.copyWith(
                        color: onHero.withValues(alpha: 0.75),
                      ),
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
