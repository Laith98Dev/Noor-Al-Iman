import '../l10n/l10n.dart';

class ProgressStrings {
  ProgressStrings._();

  static String get title => tr('Add Progress', 'إضافة حفظ');
  static String get surah => tr('Surah *', 'السورة *');
  static String get fromVerse => tr('From verse *', 'من الآية *');
  static String get toVerse => tr('To verse *', 'إلى الآية *');
  static String get date => tr('Date *', 'التاريخ *');
  static String get evaluation => tr('Evaluation', 'التقييم');
  static String get notes => tr('Notes', 'ملاحظات');
  static String get optional => tr('optional', 'اختياري');
  static String get notesLabel => tr('Notes (optional)', 'ملاحظات (اختياري)');
  static String get chooseSurah => tr('Choose a Surah', 'اختر السورة');
  static String get searchSurahs => tr('Search 114 Surahs', 'ابحث في 114 سورة');
  static String get allSurahs => tr('All 114', 'كل السور');
  static String get juzAmma => tr('Juz Amma', 'جزء عمّ');
  static String get juzTabarak => tr('Juz Tabarak', 'جزء تبارك');
  static String get weak => tr('Weak', 'ضعيف');
  static String get good => tr('Good', 'جيد');
  static String get veryGood => tr('Very good', 'جيد جدًا');
  static String get excellent => tr('Excellent', 'ممتاز');
  static String get saveRecord => tr('Save Record', 'حفظ السجل');
  static String get progressSaved => tr('Progress saved', 'تم حفظ التقدم');
  static String get notesHint => tr(
    'e.g. Needs to review verses 8 to 10',
    'مثال: يحتاج إلى مراجعة الآيات 8 إلى 10',
  );
  static String get selectSurah => tr('Choose a surah', 'اختر السورة');
  static String get invalidRange => tr(
    'The ending verse must not be before the starting verse',
    'يجب ألا تكون آية النهاية قبل آية البداية',
  );
  static String get notesTooLong =>
      tr('Use 200 characters or fewer', 'استخدم 200 حرف أو أقل');

  static String verseCount(int count) => trCount(
    count,
    en1: '1 verse',
    enMany: 'verses',
    ar1: 'آية واحدة',
    ar2: 'آيتان',
    ar3to10: 'آيات',
    arMany: 'آية',
  );
  static String onlyVerseCount(int count) => tr(
    'This surah has only $count verses',
    'هذه السورة ${verseCount(count)} فقط',
  );
  static String surahDisplay(String name, int count) =>
      '$name (${verseCount(count)})';
}
