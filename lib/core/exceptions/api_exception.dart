import 'package:dio/dio.dart';

/// Kinds of failures the UI cares about.
enum ApiErrorKind { network, unauthorized, validation, conflict, notFound, forbidden, server, unknown }

/// Single exception type thrown by every repository.
///
/// Mirrors the backend error envelope `{code, detail, fields}` produced by
/// `apps.core.exceptions.exception_handler`.
class ApiException implements Exception {
  ApiException(
    this.message, {
    this.kind = ApiErrorKind.unknown,
    this.statusCode,
    this.code,
    Map<String, List<String>>? fieldErrors,
  }) : fieldErrors = fieldErrors ?? const {};

  final String message;
  final ApiErrorKind kind;
  final int? statusCode;
  final String? code;
  final Map<String, List<String>> fieldErrors;

  bool get isNetwork => kind == ApiErrorKind.network;
  bool get isUnauthorized => kind == ApiErrorKind.unauthorized;

  /// First error message for a form field, if the backend returned one.
  String? fieldError(String field) {
    final errors = fieldErrors[field];
    return (errors == null || errors.isEmpty) ? null : errors.first;
  }

  factory ApiException.network([String? message]) => ApiException(
        message ?? 'No connection to the server. Check your internet and try again.',
        kind: ApiErrorKind.network,
      );

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return ApiException.network();
      case DioExceptionType.badResponse:
        return ApiException.fromResponse(e.response?.statusCode, e.response?.data);
      case DioExceptionType.cancel:
        return ApiException('Request was cancelled.');
      default:
        if (e.error is Exception && e.response == null) return ApiException.network();
        return ApiException(e.message ?? 'Unexpected error.');
    }
  }

  factory ApiException.fromResponse(int? status, Object? data) {
    String message = 'Server error (${status ?? '?'}).';
    String? code;
    final fields = <String, List<String>>{};
    if (data is Map) {
      if (data['detail'] != null) message = data['detail'].toString();
      code = data['code']?.toString();
      final rawFields = data['fields'];
      if (rawFields is Map) {
        rawFields.forEach((key, value) {
          fields[key.toString()] =
              value is List ? value.map((v) => v.toString()).toList() : [value.toString()];
        });
      }
      // A generic "correct the fields" message is less useful than the first concrete one.
      final nonField = fields['non_field_errors'];
      if (nonField != null && nonField.isNotEmpty) message = nonField.first;
    }
    return ApiException(message,
        kind: _kindFor(status), statusCode: status, code: code, fieldErrors: fields);
  }

  static ApiErrorKind _kindFor(int? status) {
    switch (status) {
      case 400:
        return ApiErrorKind.validation;
      case 401:
        return ApiErrorKind.unauthorized;
      case 403:
        return ApiErrorKind.forbidden;
      case 404:
        return ApiErrorKind.notFound;
      case 409:
        return ApiErrorKind.conflict;
    }
    if (status != null && status >= 500) return ApiErrorKind.server;
    return ApiErrorKind.unknown;
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
