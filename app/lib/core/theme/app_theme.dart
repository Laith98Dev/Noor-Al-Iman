import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Design tokens that Material's ColorScheme has no slot for.
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.surface2,
    required this.track,
    required this.hero,
    required this.onHero,
    required this.nav,
    required this.gold,
    required this.goldContainer,
    required this.onGoldContainer,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.warningText,
    required this.error,
    required this.errorContainer,
  });

  final Color surface2;
  final Color track;
  final Color hero;
  final Color onHero;
  final Color nav;
  final Color gold;
  final Color goldContainer;
  final Color onGoldContainer;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color warningText;
  final Color error;
  final Color errorContainer;

  static const light = AppTokens(
    surface2: AppColors.surface2,
    track: AppColors.track,
    hero: AppColors.primary,
    onHero: Colors.white,
    nav: AppColors.surface,
    gold: AppColors.secondary,
    goldContainer: AppColors.secondaryContainer,
    onGoldContainer: AppColors.text,
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    warning: AppColors.warning,
    warningContainer: AppColors.warningContainer,
    warningText: AppColors.warningText,
    error: AppColors.error,
    errorContainer: AppColors.errorContainer,
  );

  static const dark = AppTokens(
    surface2: AppColors.darkSurface2,
    track: AppColors.darkTrack,
    hero: AppColors.darkHero,
    onHero: AppColors.darkText,
    nav: AppColors.darkNav,
    gold: AppColors.darkSecondary,
    goldContainer: AppColors.darkSecondaryContainer,
    onGoldContainer: Color(0xFFEBD58A),
    success: Color(0xFF7BC981),
    successContainer: Color(0xFF1A3320),
    warning: Color(0xFFF0BE3C),
    warningContainer: Color(0xFF3A2F12),
    warningText: Color(0xFFF0C75A),
    error: AppColors.darkError,
    errorContainer: Color(0xFF3F201C),
  );

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(AppTokens? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

extension AppTokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    background: AppColors.background,
    surface: AppColors.surface,
    text: AppColors.text,
    muted: AppColors.textMuted,
    border: AppColors.border,
    error: AppColors.error,
    bar: AppColors.primary,
    onBar: Colors.white,
    tokens: AppTokens.light,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    text: AppColors.darkText,
    muted: AppColors.darkTextMuted,
    border: AppColors.darkBorder,
    error: AppColors.darkError,
    bar: AppColors.darkSurface,
    onBar: AppColors.darkText,
    tokens: AppTokens.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color primaryContainer,
    required Color onPrimaryContainer,
    required Color background,
    required Color surface,
    required Color text,
    required Color muted,
    required Color border,
    required Color error,
    required Color bar,
    required Color onBar,
    required AppTokens tokens,
  }) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: onPrimary,
          primaryContainer: primaryContainer,
          onPrimaryContainer: onPrimaryContainer,
          secondary: tokens.gold,
          onSecondary: AppColors.text,
          secondaryContainer: tokens.goldContainer,
          onSecondaryContainer: tokens.onGoldContainer,
          surface: surface,
          onSurface: text,
          onSurfaceVariant: muted,
          surfaceContainerHighest: tokens.surface2,
          outline: border,
          outlineVariant: border,
          error: error,
          onError: Colors.white,
        );
    final textTheme = AppTextStyles.textTheme(text, muted);
    final buttonText = AppTextStyles.label.copyWith(
      fontWeight: FontWeight.w600,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
    );
    OutlineInputBorder inputBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      // A soft tinted ripple instead of the default grey wash, which stayed
      // on cards and made filled buttons flash pale after a tap.
      splashFactory: InkRipple.splashFactory,
      splashColor: primary.withValues(alpha: 0.12),
      highlightColor: Colors.transparent,
      hoverColor: primary.withValues(alpha: 0.04),
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      dividerColor: border,
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: bar,
        foregroundColor: onBar,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: AppSpacing.appBarHeight,
        titleSpacing: AppSpacing.lg,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: onBar),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(side: BorderSide(color: border)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: true,
        constraints: const BoxConstraints(minHeight: AppSpacing.buttonHeight),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: 13,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: muted),
        prefixIconColor: muted,
        suffixIconColor: muted,
        errorStyle: AppTextStyles.caption.copyWith(color: error),
        errorMaxLines: 2,
        helperStyle: AppTextStyles.caption.copyWith(color: muted),
        border: inputBorder(border, 1),
        enabledBorder: inputBorder(border, 1),
        focusedBorder: inputBorder(primary, 2),
        errorBorder: inputBorder(error, 1.5),
        focusedErrorBorder: inputBorder(error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          disabledBackgroundColor: tokens.track,
          disabledForegroundColor: muted,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          shape: shape,
          textStyle: buttonText,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          shape: shape,
          side: BorderSide(color: primary),
          foregroundColor: primary,
          textStyle: buttonText,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: buttonText,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
          ),
          shape: shape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 4,
        sizeConstraints: const BoxConstraints.tightFor(width: 56, height: 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.lg),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: border)),
        side: BorderSide(color: border),
        backgroundColor: surface,
        selectedColor: primary,
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(color: onPrimary),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
        labelPadding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
        checkmarkColor: onPrimary,
        showCheckmark: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        backgroundColor: tokens.nav,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.lg),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => AppTextStyles.caption.copyWith(
            color: states.contains(WidgetState.selected) ? text : muted,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? onPrimaryContainer
                : muted,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: muted,
        labelStyle: buttonText,
        unselectedLabelStyle: AppTextStyles.label,
        dividerColor: border,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: primary, width: 3),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(AppSpacing.xl),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: muted),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.dialogRadius),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: muted.withValues(alpha: 0.45),
        dragHandleSize: const Size(32, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.vertical(
            top: Radius.circular(AppSpacing.dialogRadius),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        textStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(color: border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? AppColors.snack
            : AppColors.darkText,
        contentTextStyle: AppTextStyles.body.copyWith(
          fontSize: 14,
          color: brightness == Brightness.light
              ? AppColors.onSnack
              : AppColors.darkBackground,
        ),
        actionTextColor: AppColors.snackAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: tokens.track,
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : tokens.track,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? onPrimary : muted,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : muted,
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall,
        iconColor: muted,
      ),
    );
  }
}
