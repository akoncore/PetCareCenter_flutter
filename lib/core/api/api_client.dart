import 'package:dio/dio.dart';

import '../exceptions/api_exception.dart';
import '../storage/token_storage.dart';
import 'api_config.dart';
import 'session_events.dart';

/// The only place that performs HTTP. Repositories call it; widgets never do.
class ApiClient {
  ApiClient({
    required this._tokenStorage,
    required this._sessionEvents,
    String baseUrl = ApiConfig.baseUrl,
    Dio? dio,
  }) : dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: ApiConfig.timeout,
              receiveTimeout: ApiConfig.timeout,
              sendTimeout: ApiConfig.timeout,
              headers: {'Accept': 'application/json'},
              contentType: Headers.jsonContentType,
            )) {
    this.dio.interceptors.add(InterceptorsWrapper(onRequest: _onRequest, onError: _onError));
  }

  final Dio dio;
  final TokenStorage _tokenStorage;
  final SessionEvents _sessionEvents;

  Future<void> _onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra['auth'] != false) {
      final token = await _tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        // DRF TokenAuthentication keyword is "Token", not "Bearer".
        options.headers['Authorization'] = 'Token $token';
      }
    }
    handler.next(options);
  }

  Future<void> _onError(DioException error, ErrorInterceptorHandler handler) async {
    if (error.response?.statusCode == 401 && error.requestOptions.extra['auth'] != false) {
      await _tokenStorage.clear();
      _sessionEvents.expire();
    }
    handler.next(error);
  }

  Future<T> _send<T>(Future<Response<T>> Function() call) async {
    try {
      final response = await call();
      return response.data as T;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Options _opts(bool auth) => Options(extra: {'auth': auth});

  Future<dynamic> get(String path, {Map<String, dynamic>? query, bool auth = true}) =>
      _send(() => dio.get<dynamic>(path, queryParameters: query, options: _opts(auth)));

  Future<dynamic> post(String path, {Object? data, bool auth = true}) =>
      _send(() => dio.post<dynamic>(path, data: data, options: _opts(auth)));

  Future<dynamic> patch(String path, {Object? data}) =>
      _send(() => dio.patch<dynamic>(path, data: data, options: _opts(true)));

  Future<void> delete(String path) =>
      _send(() => dio.delete<dynamic>(path, options: _opts(true)));
}
