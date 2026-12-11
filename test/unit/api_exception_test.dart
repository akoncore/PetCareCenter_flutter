import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/core/exceptions/api_exception.dart';

void main() {
  test('parses the backend error envelope with field errors', () {
    final e = ApiException.fromResponse(400, {
      'code': 'validation_error',
      'detail': 'Please correct the indicated fields.',
      'fields': {
        'email': ['Enter a valid email address.'],
        'password': ['Too short.', 'Too common.'],
      },
    });
    expect(e.kind, ApiErrorKind.validation);
    expect(e.code, 'validation_error');
    expect(e.fieldError('email'), 'Enter a valid email address.');
    expect(e.fieldErrors['password'], hasLength(2));
    expect(e.fieldError('name'), isNull);
  });

  test('non_field_errors become the message; 401/409 map to kinds', () {
    final e = ApiException.fromResponse(400, {
      'code': 'validation_error',
      'detail': 'Please correct the indicated fields.',
      'fields': {
        'non_field_errors': ['Invalid login credentials.']
      },
    });
    expect(e.message, 'Invalid login credentials.');
    expect(ApiException.fromResponse(401, {'detail': 'x'}).isUnauthorized, isTrue);
    expect(ApiException.fromResponse(409, {'code': 'slot_conflict', 'detail': 'x'}).kind,
        ApiErrorKind.conflict);
  });

  test('connection errors are network errors', () {
    final e = ApiException.fromDio(DioException.connectionError(
        requestOptions: RequestOptions(path: '/pets/'), reason: 'refused'));
    expect(e.isNetwork, isTrue);
  });
}
