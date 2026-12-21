import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/data/models/report_models.dart';
import 'package:noor_al_iman/data/repositories/report_repository.dart';
import 'package:noor_al_iman/providers/report_provider.dart';

class MockReportRepository extends Mock implements ReportRepository {}

void main() {
  late MockReportRepository repository;
  late ReportProvider provider;

  const report = ReportData(
    attendance: [],
    studentsWithoutGifts: [],
    classesAboveAverage: ClassesAboveAverageReport(average: 7.5, classes: []),
    memorizationCount: 58,
  );

  setUp(() {
    repository = MockReportRepository();
    provider = ReportProvider(repository);
  });

  test('loads reports for the selected range', () async {
    when(
      () => repository.load(from: '2026-12-01', to: '2026-12-20'),
    ).thenAnswer((_) async => report);

    await provider.load(from: '2026-12-01', to: '2026-12-20');

    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, isNull);
    expect(provider.report?.memorizationCount, 58);
    verify(
      () => repository.load(from: '2026-12-01', to: '2026-12-20'),
    ).called(1);
  });

  test('keeps the API error message', () async {
    when(
      () => repository.load(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenThrow(
      ApiException(code: 'NO_CONNECTION', message: 'No internet connection'),
    );

    await provider.load();

    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, 'No internet connection');
  });
}
