import '../../core/network/api_client.dart';
import '../models/memorization_record.dart';

class MemorizationRepository {
  MemorizationRepository(this._api);

  final ApiClient _api;

  Future<List<MemorizationRecord>> list(int studentId) async {
    final data = await _api.get('/students/$studentId/memorization') as List;
    return data
        .map(
          (item) => MemorizationRecord.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<MemorizationRecord> add(
    int studentId,
    MemorizationInput input,
  ) async => MemorizationRecord.fromJson(
    await _api.post('/students/$studentId/memorization', body: input.toJson())
        as Map<String, dynamic>,
  );
}
