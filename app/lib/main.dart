import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'providers/language_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final storage = TokenStorage();
  // Read the saved language first, so the first frame is already in it.
  final language = LanguageProvider(storage);
  await language.load();
  runApp(
    NoorApp(storage: storage, api: ApiClient(storage), language: language),
  );
}
