import '../l10n/l10n.dart';

class GiftStrings {
  GiftStrings._();

  static String get catalog => tr('Gift Catalog', 'قائمة الهدايا');
  static String typesCount(int n) => trCount(
    n,
    en1: '1 gift type',
    enMany: 'gift types',
    ar1: 'نوع هدية واحد',
    ar2: 'نوعا هدايا',
    ar3to10: 'أنواع هدايا',
    arMany: 'نوع هدية',
  );
  static String givenTimes(int n) => L10n.isArabic
      ? 'أُعطيت ${trCount(n, en1: '', enMany: '', ar1: 'مرة واحدة', ar2: 'مرتين', ar3to10: 'مرات', arMany: 'مرة')}'
      : (n == 1 ? 'Given 1 time' : 'Given $n times');
  static String get emptyCatalog => tr(
    'No gift types yet. Add the first one.',
    'لا توجد أنواع هدايا بعد. أضف أول نوع.',
  );
  static String get newGift => tr('New gift type', 'نوع هدية جديد');
  static String get giftName => tr('Gift name', 'اسم الهدية');
  static String get giftNameHint => tr('e.g. Prayer beads', 'مثال: مسبحة');
  static String get add => tr('Add', 'إضافة');
  static String get added => tr('Gift type added', 'تمت إضافة نوع الهدية');
  static String get giveGift => tr('Give Gift', 'منح هدية');
  static String get chooseGift => tr('Choose a gift', 'اختر الهدية');
  static String get pickOne => tr('Pick one', 'اختر واحدة');
  static String get date => tr('Date', 'التاريخ');
  static String giving(String gift, String name) =>
      tr('Giving $gift to $name', 'منح $gift إلى $name');
  static String lastSurah(String surah) =>
      tr('Last: Surah $surah', 'آخر حفظ: سورة $surah');
  static String get given => tr('Gift given', 'تم منح الهدية');
  static String get noGifts => tr('No gifts yet.', 'لا توجد هدايا بعد.');
  static String fromTeacher(String name) => tr('From $name', 'من $name');
  static String givenBy(String name) => tr('Given by $name', 'منحها $name');
}
