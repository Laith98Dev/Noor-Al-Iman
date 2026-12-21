import '../../core/network/api_client.dart';
import '../models/ref.dart';

class ZipCodeLookup {
  const ZipCodeLookup({required this.zipCode, required this.city, this.state});
  final String zipCode;
  final String city;
  final String? state;
  factory ZipCodeLookup.fromJson(Map<String, dynamic> json) => ZipCodeLookup(
    zipCode: json['zip_code'] as String,
    city: json['city'] as String,
    state: json['state'] as String?,
  );
}

class LookupRepository {
  LookupRepository(this._api);
  final ApiClient _api;

  Future<ZipCodeLookup> getZipCode(String zip) async => ZipCodeLookup.fromJson(
    await _api.get('/zipcodes/$zip') as Map<String, dynamic>,
  );
  Future<List<Ref>> getTeachers() => _refs('/teachers');
  Future<List<Ref>> getSupervisors() => _refs('/supervisors');
  Future<List<Ref>> getCurricula() => _refs('/curricula');
  Future<Ref> createCurriculum(String name) async => Ref.fromJson(
    await _api.post('/curricula', body: {'name': name}) as Map<String, dynamic>,
  );

  Future<List<Ref>> _refs(String path) async => (await _api.get(path) as List)
      .map((item) => Ref.fromJson(item as Map<String, dynamic>))
      .toList();
}
