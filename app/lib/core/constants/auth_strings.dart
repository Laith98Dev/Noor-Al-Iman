import '../l10n/l10n.dart';

class AuthStrings {
  AuthStrings._();

  static String get welcomeBack => tr('Welcome back', 'أهلًا بعودتك');
  static String get signInToContinue =>
      tr('Sign in to continue', 'سجّل الدخول للمتابعة');
  static String get iAmA => tr('I am a', 'أنا');
  static String get email => tr('Email', 'البريد الإلكتروني');
  static String get password => tr('Password', 'كلمة المرور');
  static String get signIn => tr('Sign in', 'تسجيل الدخول');
  static String get forgotPassword =>
      tr('Forgot password?', 'نسيت كلمة المرور؟');
  static String get forgotPasswordHelp => tr(
    'Please contact the center admin to reset your password.',
    'تواصل مع مدير المركز لإعادة تعيين كلمة المرور.',
  );
  static String get staffAccounts => tr(
    'Staff accounts are created by the center admin.',
    'حسابات الموظفين يُنشئها مدير المركز.',
  );
  static String get wrongLogin => tr(
    'Email, password or role is not correct',
    'البريد الإلكتروني أو كلمة المرور أو الدور غير صحيح',
  );
  static String get passwordHint =>
      tr('Enter your password', 'أدخل كلمة المرور');
  static const emailHint = 'name@nooraliman.jo';
  static String get showPassword => tr('Show password', 'إظهار كلمة المرور');
  static String get hidePassword => tr('Hide password', 'إخفاء كلمة المرور');
}
