import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noor_al_iman/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('text styles have no extra letter spacing', () {
    final t = AppTheme.light.textTheme;
    for (final style in [
      t.bodyLarge,
      t.bodyMedium,
      t.bodySmall,
      t.labelLarge,
      t.labelMedium,
      t.titleLarge,
    ]) {
      expect(style?.letterSpacing, 0);
    }
    expect(t.headlineSmall!.letterSpacing, lessThan(0));
  });
}
