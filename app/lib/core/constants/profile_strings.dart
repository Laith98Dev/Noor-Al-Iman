import '../l10n/l10n.dart';

class ProfileStrings {
  ProfileStrings._();

  static String get profile => tr('Profile', 'حسابي');
  static String get changePassword =>
      tr('Change password', 'تغيير كلمة المرور');
  static String get oldPassword =>
      tr('Current password', 'كلمة المرور الحالية');
  static String get newPassword => tr('New password', 'كلمة المرور الجديدة');
  static String get confirmPassword =>
      tr('Confirm new password', 'تأكيد كلمة المرور الجديدة');
  static String get passwordChanged =>
      tr('Password changed', 'تم تغيير كلمة المرور');
  static String get passwordsMatch =>
      tr('Passwords do not match', 'كلمتا المرور غير متطابقتين');
  static String get darkMode => tr('Dark mode', 'الوضع الداكن');
  static String get language => tr('Language', 'اللغة');
  static String get about => tr('About the app', 'عن التطبيق');
  static String get logOut => tr('Log out', 'تسجيل الخروج');
  static String get logOutTitle => tr('Log out?', 'تسجيل الخروج؟');
  static String get logOutMessage => tr(
    'You will need your email and password to sign in again.',
    'ستحتاج إلى بريدك الإلكتروني وكلمة المرور لتسجيل الدخول مرة أخرى.',
  );
  static String get version =>
      tr('Noor Al-Iman · Version 1.0', 'نور الإيمان · الإصدار 1.0');
  static const english = 'English';
  static const arabic = 'العربية';
  static String get tagline =>
      tr('Quran Memorization Center', 'مركز تحفيظ القرآن الكريم');
  static String get versionOnly => tr('Version 1.0', 'الإصدار 1.0');
  static String get chooseLanguage => tr('Choose language', 'اختر اللغة');
}
