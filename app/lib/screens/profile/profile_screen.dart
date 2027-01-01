import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/l10n/l10n.dart';
import '../../core/constants/profile_strings.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/initials_avatar.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../widgets/app_logo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(ProfileStrings.profile)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
        children: [
          Center(
            child: Column(
              children: [
                InitialsAvatar(initials: user.initials, radius: 44),
                const SizedBox(height: 10),
                Text(
                  user.fullName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                _RoleChip(role: user.role),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  user.email ?? '',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _Row(
                  icon: Icons.lock_outline_rounded,
                  label: ProfileStrings.changePassword,
                  onTap: () => _showPasswordSheet(context),
                ),
                const Divider(),
                _Row(
                  icon: Icons.dark_mode_outlined,
                  label: ProfileStrings.darkMode,
                  onTap: () =>
                      context.read<ThemeProvider>().setDark(!theme.isDark),
                  trailing: Switch(
                    value: theme.isDark,
                    onChanged: (value) =>
                        context.read<ThemeProvider>().setDark(value),
                  ),
                ),
                const Divider(),
                _Row(
                  icon: Icons.language_rounded,
                  label: ProfileStrings.language,
                  subtitle: context.watch<LanguageProvider>().isArabic
                      ? ProfileStrings.arabic
                      : ProfileStrings.english,
                  onTap: () => _showLanguageSheet(context),
                ),
                const Divider(),
                _Row(
                  icon: Icons.info_outline_rounded,
                  label: ProfileStrings.about,
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: AppStrings.appName,
                    applicationVersion: ProfileStrings.versionOnly,
                    applicationIcon: const AppLogo(size: 40, onHero: false),
                    children: [Text(ProfileStrings.tagline)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: ProfileStrings.logOut,
            variant: AppButtonVariant.outlinedDanger,
            icon: Icons.logout_rounded,
            onPressed: () async {
              final ok = await ConfirmDialog.show(
                context,
                title: ProfileStrings.logOutTitle,
                message: ProfileStrings.logOutMessage,
                confirmLabel: ProfileStrings.logOut,
                danger: true,
              );
              if (ok && context.mounted) {
                await context.read<AuthProvider>().logout();
                if (context.mounted) context.go(Routes.login);
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Text(
              ProfileStrings.version,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = switch (role) {
      UserRole.admin => AppStrings.admin,
      UserRole.teacher => AppStrings.teacher,
      UserRole.supervisor => AppStrings.supervisor,
    };
    return Container(
      height: 26,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: ShapeDecoration(
        color: scheme.primaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.badge_outlined,
            size: 16,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.tokens.surface2,
                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                ),
                child: Icon(icon, color: scheme.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: textTheme.bodySmall),
                  ],
                ),
              ),
              trailing ??
                  (onTap == null
                      ? const SizedBox.shrink()
                      : Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        )),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showLanguageSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (_) => const _LanguageSheet(),
    );

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final scheme = Theme.of(context).colorScheme;
    Widget option(AppLanguage value, String label) => ListTile(
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xl,
      ),
      title: Text(label),
      trailing: language.language == value
          ? Icon(Icons.check_circle_rounded, color: scheme.primary)
          : null,
      onTap: () {
        Navigator.of(context).pop();
        context.read<LanguageProvider>().set(value);
      },
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.xl,
              ),
              child: Text(
                ProfileStrings.chooseLanguage,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            option(AppLanguage.ar, ProfileStrings.arabic),
            option(AppLanguage.en, ProfileStrings.english),
          ],
        ),
      ),
    );
  }
}

Future<void> _showPasswordSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => const _PasswordSheet(),
    );

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet();
  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await context.read<AuthProvider>().changePassword(
      _old.text,
      _new.text,
    );
    if (ok && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ProfileStrings.passwordChanged)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        inset + AppSpacing.xl,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ProfileStrings.changePassword,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: ProfileStrings.oldPassword,
              controller: _old,
              obscureText: true,
              validator: Validators.required,
              errorText: auth.fieldErrors['old_password'],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: ProfileStrings.newPassword,
              controller: _new,
              obscureText: true,
              validator: Validators.password,
              errorText: auth.fieldErrors['new_password'],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: ProfileStrings.confirmPassword,
              controller: _confirm,
              obscureText: true,
              validator: (value) =>
                  value != _new.text ? ProfileStrings.passwordsMatch : null,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: AppStrings.save,
              onPressed: _save,
              isLoading: auth.isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
