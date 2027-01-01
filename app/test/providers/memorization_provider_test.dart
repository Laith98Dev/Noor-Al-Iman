import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/data/models/memorization_record.dart';
import 'package:noor_al_iman/data/repositories/memorization_repository.dart';
import 'package:noor_al_iman/providers/memorization_provider.dart';

class _MockRepository extends Mock implements MemorizationRepository {}

void main() {
  late _MockRepository repository;
  late MemorizationProvider provider;

  setUpAll(
    () => registerFallbackValue(
      const MemorizationInput(
        surahName: 'Al-Ikhlas',
        fromVerse: 1,
        toVerse: 4,
        date: '2026-11-10',
      ),
    ),
  );
  setUp(() {
    repository = _MockRepository();
    provider = MemorizationProvider(repository);
  });

  test('add prepends the saved record', () async {
    const record = MemorizationRecord(
      id: 3,
      studentId: 7,
      surahName: 'Al-Ikhlas',
      fromVerse: 1,
      toVerse: 4,
      versesCount: 4,
      date: '2026-11-10',
    );
    when(() => repository.add(7, any())).thenAnswer((_) async => record);
    final result = await provider.add(
      7,
      const MemorizationInput(
        surahName: 'Al-Ikhlas',
        fromVerse: 1,
        toVerse: 4,
        date: '2026-11-10',
      ),
    );
    expect(result, record);
    expect(provider.records, [record]);
    expect(provider.isSaving, isFalse);
  });

  test('add retains API field errors', () async {
    when(() => repository.add(7, any())).thenThrow(
      ApiException(
        code: 'VALIDATION_FAILED',
        message: 'Invalid',
        fields: {'to_verse': 'Too high'},
      ),
    );
    await provider.add(
      7,
      const MemorizationInput(
        surahName: 'Al-Ikhlas',
        fromVerse: 1,
        toVerse: 5,
        date: '2026-11-10',
      ),
    );
    expect(provider.fieldErrors['to_verse'], 'Too high');
    expect(provider.isSaving, isFalse);
  });
}
