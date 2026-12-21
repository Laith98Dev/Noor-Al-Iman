import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/core/constants/surahs.dart';

void main() {
  test('the Quran has 114 surahs and 6236 verses', () {
    expect(surahs, hasLength(114));
    expect(surahs.fold<int>(0, (total, surah) => total + surah.verses), 6236);
  });
}
