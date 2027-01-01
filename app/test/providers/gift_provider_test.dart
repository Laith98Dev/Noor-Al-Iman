import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/data/models/gift.dart';
import 'package:noor_al_iman/data/models/ref.dart';
import 'package:noor_al_iman/data/repositories/gift_repository.dart';
import 'package:noor_al_iman/providers/gift_provider.dart';

class _MockRepo extends Mock implements GiftRepository {}

void main() {
  late _MockRepo repo;
  late GiftProvider provider;

  setUp(() {
    repo = _MockRepo();
    provider = GiftProvider(repo);
  });

  test('giving a gift adds it first and counts it', () async {
    when(
      () => repo.types(),
    ).thenAnswer((_) async => const [GiftType(name: 'Mushaf', timesGiven: 2)]);
    when(() => repo.give(7, 'Mushaf', '2026-12-20')).thenAnswer(
      (_) async => const GiftEvent(
        giftId: 99,
        giftName: 'Mushaf',
        studentId: 7,
        teacher: Ref(id: 2, name: 'Yahya Mansour'),
        date: '2026-12-20',
      ),
    );

    await provider.loadTypes();
    final error = await provider.give(7, 'Mushaf', '2026-12-20');

    expect(error, isNull);
    expect(provider.giftsOf(7)!.first.giftId, 99);
    expect(provider.types.first.timesGiven, 3);
    expect(provider.isSaving, isFalse);
  });

  test('duplicate gift type returns the API message', () async {
    when(() => repo.addType('Mushaf')).thenThrow(
      ApiException(
        code: 'DUPLICATE',
        message: 'This record already exists.',
        statusCode: 409,
      ),
    );

    expect(await provider.addType('Mushaf'), 'This record already exists.');
  });

  test('a refused date is kept for the date field', () async {
    when(() => repo.give(7, 'Mushaf', '2027-01-02')).thenThrow(
      ApiException(
        code: 'VALIDATION_FAILED',
        message: 'Please check the highlighted fields.',
        statusCode: 422,
        fields: const {'date': 'Cannot be in the future.'},
      ),
    );

    final error = await provider.give(7, 'Mushaf', '2027-01-02');

    expect(error, 'Cannot be in the future.');
    expect(provider.giveErrors['date'], 'Cannot be in the future.');
    provider.clearGiveErrors();
    expect(provider.giveErrors, isEmpty);
  });
}
