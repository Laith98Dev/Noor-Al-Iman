import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/auth_strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../data/models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/geo_pattern.dart';
import '../../widgets/segmented_picker.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _submitted = false;
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.teacher;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthProvider>().login(
      _email.text,
      _password.text,
      _role,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const _Hero(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.xl,
                      ),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: _submitted
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              AuthStrings.welcomeBack,
                              style: textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AuthStrings.signInToContinue,
                              style: textTheme.bodyMedium?.copyWith(
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(AuthStrings.iAmA, style: textTheme.labelLarge),
                            const SizedBox(height: 6),
                            SegmentedPicker<UserRole>(
                              options: [
                                (UserRole.admin, AppStrings.admin),
                                (UserRole.teacher, AppStrings.teacher),
                                (UserRole.supervisor, AppStrings.supervisor),
                              ],
                              value: _role,
                              onChanged: (role) => setState(() => _role = role),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppTextField(
                              label: AuthStrings.email,
                              hint: AuthStrings.emailHint,
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icons.mail_outline_rounded,
                              validator: Validators.email,
                              errorText: auth.fieldErrors['email'],
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppTextField(
                              label: AuthStrings.password,
                              hint: AuthStrings.passwordHint,
                              controller: _password,
                              obscureText: _obscure,
                              prefixIcon: Icons.lock_outline_rounded,
                              validator: Validators.required,
                              errorText: auth.fieldErrors['password'],
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              suffixIcon: IconButton(
                                tooltip: AuthStrings.showPassword,
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal: AppSpacing.xs,
                                      ),
                                ),
                                onPressed: () => ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AuthStrings.forgotPasswordHelp,
                                        ),
                                      ),
                                    ),
                                child: Text(AuthStrings.forgotPassword),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppButton(
                              label: AuthStrings.signIn,
                              onPressed: _submit,
                              isLoading: auth.isLoading,
                            ),
                            if (auth.errorMessage != null) ...[
                              const SizedBox(height: AppSpacing.lg),
                              _LoginError(message: auth.errorMessage!),
                            ],
                            const Spacer(),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              AuthStrings.staffAccounts,
                              textAlign: TextAlign.center,
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppSpacing.xl),
      ),
      child: ColoredBox(
        color: context.tokens.hero,
        child: GeoPattern(
          child: SizedBox(
            width: double.infinity,
            height: top + 176,
            child: Padding(
              padding: EdgeInsets.only(top: top),
              child: const Center(child: AppLogo(showName: true)),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginError extends StatelessWidget {
  const _LoginError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tokens.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, color: tokens.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: tokens.error),
            ),
          ),
        ],
      ),
    );
  }
}
