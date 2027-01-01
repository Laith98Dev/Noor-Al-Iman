import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/notifications/phone_notifier.dart';
import 'core/storage/token_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = TokenStorage();
  runApp(
    NoorApp(
      storage: storage,
      api: ApiClient(storage),
      phone: LocalPhoneNotifier(),
    ),
  );
}
