import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';
import 'package:noor_al_iman/core/l10n/l10n.dart';

/// Runs before every test file. Tests check English text unless they switch
/// to Arabic themselves.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await initializeDateFormatting();
  L10n.use(AppLanguage.en);
  await testMain();
}
