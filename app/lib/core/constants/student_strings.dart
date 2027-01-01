import '../l10n/l10n.dart';

class StudentStrings {
  StudentStrings._();

  static String get students => tr('Students', 'الطلاب');
  static String get searchHint =>
      tr('Search by name or ID', 'ابحث بالاسم أو الرقم');
  static String get clearSearch => tr('Clear search', 'مسح البحث');
  static String get all => tr('All', 'الكل');
  static String count(int n) => trCount(
    n,
    en1: '1 student',
    enMany: 'students',
    ar1: 'طالب واحد',
    ar2: 'طالبان',
    ar3to10: 'طلاب',
    arMany: 'طالبًا',
  );
  static String get emptyList => tr(
    'No students yet. Add the first one.',
    'لا يوجد طلاب بعد. أضف أول طالب.',
  );
  static String get emptySearch =>
      tr('No students match your search.', 'لا يوجد طلاب يطابقون البحث.');
  static String get addStudent => tr('Add Student', 'إضافة طالب');
  static String get editStudent => tr('Edit Student', 'تعديل الطالب');
  static String get saveStudent => tr('Save Student', 'حفظ الطالب');
  static String get firstName => tr('First name', 'الاسم الأول');
  static String get lastName => tr('Last name', 'اسم العائلة');
  static String get firstNameHint => tr('e.g. Ahmad', 'مثال: أحمد');
  static String get lastNameHint => tr('e.g. Haddad', 'مثال: الحداد');
  static String get birthDate => tr('Date of birth', 'تاريخ الميلاد');
  static String get selectDate => tr('Select date', 'اختر التاريخ');
  static String get gender => tr('Gender', 'الجنس');
  static String get male => tr('Male', 'ذكر');
  static String get female => tr('Female', 'أنثى');
  static String get phone => tr('Phone number', 'رقم الهاتف');
  static const phoneHint = '07X XXX XXXX';
  static String get street => tr('Street', 'الشارع');
  static String get streetHint => tr('Street name', 'اسم الشارع');
  static String get zipCode => tr('Zip code', 'الرمز البريدي');
  static String get unknownZip => tr('Unknown zip code', 'رمز بريدي غير معروف');
  static String get classroom => tr('Classroom', 'الصف');
  static String get chooseClassroom => tr('Choose a classroom', 'اختر الصف');
  static String get noClassroom => tr('No classroom', 'بدون صف');
  static String get full => tr('full', 'ممتلئ');
  static String get studentSaved => tr('Student saved', 'تم حفظ الطالب');
  static String get profile => tr('Student Profile', 'ملف الطالب');
  static String idLine(int id) => tr('ID $id', 'الرقم $id');
  static String classLine(String name) => tr('Class $name', 'صف $name');
  static String ageLine(int age) => tr('Age $age', 'العمر $age');
  static String lastSurah(String name) => tr('Last: $name', 'آخر حفظ: $name');
  static String get active => tr('Active', 'نشط');
  static String get inactive => tr('Inactive', 'غير نشط');
  static String get surahs => tr('Surahs', 'السور');
  static String get attendance => tr('Attendance', 'الحضور');
  static String get gifts => tr('Gifts', 'الهدايا');
  static String get progress => tr('Progress', 'الحفظ');
  static String get addProgress => tr('Add Progress', 'إضافة حفظ');
  static String get giveGift => tr('Give Gift', 'منح هدية');
  static String get edit => tr('Edit', 'تعديل');
  static String get markInactive => tr('Mark inactive', 'تعيين كغير نشط');
  static String get markActive => tr('Mark active', 'تعيين كنشط');
  static String get delete => tr('Delete', 'حذف');
  static String get deleteTitle => tr('Delete student?', 'حذف الطالب؟');
  static String get deleteMessage => tr(
    'This removes the student and their progress and gifts. This cannot be undone.',
    'سيؤدي هذا إلى حذف الطالب وسجلات حفظه وهداياه، ولا يمكن التراجع عنه.',
  );
  static String get cannotDeleteTitle =>
      tr('Cannot delete student', 'لا يمكن حذف الطالب');
  static String get cannotDeleteMessage => tr(
    'This student has attendance records, so they cannot be deleted. You can mark them as inactive instead.',
    'لهذا الطالب سجلات حضور، لذلك لا يمكن حذفه. يمكنك تعيينه كغير نشط بدلًا من ذلك.',
  );
  static String get deleted => tr('Student deleted', 'تم حذف الطالب');
  static String get markedInactive =>
      tr('Student marked inactive', 'تم تعيين الطالب كغير نشط');
  static String get markedActive =>
      tr('Student marked active', 'تم تعيين الطالب كنشط');
  static String cityLine(String city) => tr('City: $city', 'المدينة: $city');
}
