import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/profile_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/geo_pattern.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: tokens.hero,
      body: GeoPattern(
        child: SizedBox.expand(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 136,
                      height: 136,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(36),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: const Center(child: AppLogo(size: 96)),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppStrings.appName,
                      style: textTheme.displaySmall?.copyWith(
                        color: tokens.onHero,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ProfileStrings.tagline,
                      style: textTheme.bodyMedium?.copyWith(
                        color: tokens.onHero.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 64,
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: tokens.gold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      ProfileStrings.versionOnly,
                      style: textTheme.labelSmall?.copyWith(
                        color: tokens.onHero.withValues(alpha: 0.7),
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
