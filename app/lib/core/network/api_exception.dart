import 'package:dio/dio.dart';

import '../constants/app_strings.dart';
import '../l10n/server_messages.dart';

class ApiException implements Exception {
  ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.fields = const {},
  });

  final String code;
  final String message;
  final int? statusCode;
  final Map<String, String> fields;

  bool get isNoConnection => code == 'NO_CONNECTION';

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          code: 'NO_CONNECTION',
          message: AppStrings.noConnection,
        );
      default:
        break;
    }
    final data = e.response?.data;
    if (data is Map && data['error'] is Map) {
      final error = data['error'] as Map;
      final fields = <String, String>{};
      if (error['fields'] is Map) {
        (error['fields'] as Map).forEach(
          (key, value) => fields['$key'] = ServerMessages.translate('$value'),
        );
      }
      return ApiException(
        code: '${error['code'] ?? 'SERVER_ERROR'}',
        message: error['message'] == null
            ? AppStrings.somethingWrong
            : ServerMessages.translate('${error['message']}'),
        statusCode: e.response?.statusCode,
        fields: fields,
      );
    }
    return ApiException(
      code: 'SERVER_ERROR',
      message: AppStrings.somethingWrong,
      statusCode: e.response?.statusCode,
    );
  }

  @override
  String toString() => message;
}
