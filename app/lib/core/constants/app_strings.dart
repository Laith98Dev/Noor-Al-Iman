import '../l10n/l10n.dart';

/// Every user facing string lives in these classes, in English and Arabic.
class AppStrings {
  AppStrings._();

  static String get appName => tr('Noor Al-Iman', 'نور الإيمان');

  // General
  static String get retry => tr('Try again', 'حاول مرة أخرى');
  static String get cancel => tr('Cancel', 'إلغاء');
  static String get save => tr('Save', 'حفظ');
  static String get delete => tr('Delete', 'حذف');
  static String get edit => tr('Edit', 'تعديل');
  static String get confirm => tr('Confirm', 'تأكيد');
  static String get loading => tr('Loading...', 'جارٍ التحميل...');
  static String get noConnection =>
      tr('No internet connection', 'لا يوجد اتصال بالإنترنت');
  static String get somethingWrong => tr(
    'Something went wrong. Please try again.',
    'حدث خطأ ما. حاول مرة أخرى.',
  );
  static String get comingSoon =>
      tr('This screen is coming soon.', 'هذه الشاشة قادمة قريبًا.');
  static String get saved => tr('Saved', 'تم الحفظ');

  // Roles
  static String get admin => tr('Admin', 'مدير');
  static String get teacher => tr('Teacher', 'معلم');
  static String get supervisor => tr('Supervisor', 'مشرف');

  // Tabs
  static String get tabHome => tr('Home', 'الرئيسية');
  static String get tabStudents => tr('Students', 'الطلاب');
  static String get tabClasses => tr('Classes', 'الصفوف');
  static String get tabReports => tr('Reports', 'التقارير');
  static String get tabProfile => tr('Profile', 'حسابي');

  // Validation
  static String get required => tr('This field is required', 'هذا الحقل مطلوب');
  static String get invalidEmail =>
      tr('Enter a valid email', 'أدخل بريدًا إلكترونيًا صحيحًا');
  static String get passwordTooShort =>
      tr('At least 6 characters', '6 أحرف على الأقل');
  static String get nameLength =>
      tr('Between 2 and 50 characters', 'من 2 إلى 50 حرفًا');
  static String get invalidPhone => tr(
    'Use a Jordanian number like 0791234567',
    'استخدم رقمًا أردنيًا مثل 0791234567',
  );
  static String get invalidNumber =>
      tr('Enter a whole number', 'أدخل رقمًا صحيحًا');
  static String get dateInFuture => tr(
    'The date cannot be in the future',
    'لا يمكن أن يكون التاريخ في المستقبل',
  );
  static String between(int min, int max) =>
      tr('Between $min and $max', 'من $min إلى $max');
}
