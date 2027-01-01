import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/core/constants/app_strings.dart';
import 'package:noor_al_iman/core/constants/student_strings.dart';
import 'package:noor_al_iman/core/constants/surahs.dart';
import 'package:noor_al_iman/core/l10n/data_labels.dart';
import 'package:noor_al_iman/core/l10n/l10n.dart';
import 'package:noor_al_iman/core/l10n/server_messages.dart';
import 'package:noor_al_iman/core/utils/date_utils.dart';

void main() {
  setUp(() => L10n.use(AppLanguage.ar));
  tearDown(() => L10n.use(AppLanguage.en));

  test('the default language is Arabic', () {
    expect(AppLanguage.fromCode(null), AppLanguage.ar);
    expect(AppLanguage.fromCode('en'), AppLanguage.en);
  });

  test('strings switch with the language', () {
    expect(AppStrings.save, 'حفظ');
    L10n.use(AppLanguage.en);
    expect(AppStrings.save, 'Save');
  });

  test('Arabic counts use the right plural form', () {
    expect(StudentStrings.count(1), 'طالب واحد');
    expect(StudentStrings.count(2), 'طالبان');
    expect(StudentStrings.count(5), '5 طلاب');
    expect(StudentStrings.count(30), '30 طالبًا');
  });

  test('every Surah has its own Arabic name', () {
    expect(surahNamesAr, hasLength(114));
    expect(surahNamesAr.toSet(), hasLength(114));
    expect(surahs.firstWhere((s) => s.number == 110).label, 'النصر');
    expect(DataLabels.surah('Al-Fatihah'), 'الفاتحة');
  });

  test('API values are shown in Arabic, unknown ones unchanged', () {
    expect(DataLabels.status('Late'), 'متأخر');
    expect(DataLabels.evaluation('Very good'), 'جيد جدًا');
    expect(DataLabels.gift('Mushaf'), 'مصحف');
    expect(DataLabels.gift('Prayer beads'), 'Prayer beads');
    expect(DataLabels.curriculum('Juz Amma'), 'جزء عمّ');
  });

  test('server messages are translated, with numbers kept', () {
    expect(
      ServerMessages.translate('Cannot be in the future.'),
      'لا يمكن أن يكون في المستقبل.',
    );
    expect(
      ServerMessages.translate('Must be at least 6 characters.'),
      'يجب ألا يقل عن 6 أحرف.',
    );
    expect(ServerMessages.translate('Some new message.'), 'Some new message.');
  });

  test('Arabic dates use Arabic month names and 0 to 9 digits', () {
    final text = AppDates.short(DateTime(2027, 1, 2));
    expect(text, contains('يناير'));
    expect(text, contains('2027'));
    expect(text, isNot(contains('٢')));
  });
}
