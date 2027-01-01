import '../../core/network/api_client.dart';
import '../models/gift.dart';

class GiftRepository {
  GiftRepository(this._api);

  final ApiClient _api;

  Future<List<GiftType>> types() async =>
      (await _api.get('/gift-types') as List)
          .map((e) => GiftType.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<GiftType> addType(String name) async => GiftType.fromJson(
    await _api.post('/gift-types', body: {'name': name})
        as Map<String, dynamic>,
  );

  Future<List<GiftEvent>> forStudent(int studentId) async =>
      (await _api.get('/students/$studentId/gifts') as List)
          .map((e) => GiftEvent.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<GiftEvent> give(int studentId, String typeName, String date) async =>
      GiftEvent.fromJson(
        await _api.post(
          '/students/$studentId/gifts',
          body: {'type_name': typeName, 'date': date},
        ) as Map<String, dynamic>,
      );
}
