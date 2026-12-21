import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/core/constants/app_strings.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';

void main() {
  final options = RequestOptions(path: '/students');

  test('connection errors become NO_CONNECTION', () {
    final e = ApiException.fromDio(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      ),
    );
    expect(e.code, 'NO_CONNECTION');
    expect(e.message, AppStrings.noConnection);
  });

  test('API error body is read with fields', () {
    final e = ApiException.fromDio(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: 422,
          data: {
            'error': {
              'code': 'VALIDATION_FAILED',
              'message': 'Please check the highlighted fields.',
              'fields': {'first_name': 'This field is required.'},
            },
          },
        ),
      ),
    );
    expect(e.code, 'VALIDATION_FAILED');
    expect(e.statusCode, 422);
    expect(e.fields['first_name'], 'This field is required.');
  });
}
