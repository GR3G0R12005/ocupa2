import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'config.dart';
import 'token_storage.dart';

/// Cliente HTTP central. Envuelve Dio, agrega el JWT en cada petición y
/// normaliza la respuesta `{ ok, data }` del API de Ocupa2.
class ApiClient {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  /// Se invoca cuando el servidor responde 401 (token vencido/ inválido).
  void Function()? onUnauthorized;

  ApiClient(this._tokenStorage)
      : _dio = Dio(BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json'},
          // No lanzar por códigos <500 aquí; los tratamos nosotros.
          validateStatus: (s) => s != null && s < 500,
        )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _tokenStorage.readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }

  Dio get raw => _dio;

  /// Ejecuta la petición y devuelve el cuerpo. Si el cuerpo tiene la forma
  /// `{ ok, data }`, devuelve `data`; de lo contrario devuelve el cuerpo tal cual.
  Future<dynamic> _request(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
  }) async {
    try {
      final res = await _dio.request(
        path,
        data: data,
        queryParameters: query,
        options: Options(method: method),
      );
      final status = res.statusCode ?? 0;
      final body = res.data;

      if (status >= 200 && status < 300) {
        if (body is Map && body.containsKey('data')) return body['data'];
        return body;
      }

      // Error 4xx: construir ApiException a partir del cuerpo.
      if (status == 401) onUnauthorized?.call();
      throw ApiException.fromDio(DioException(
        requestOptions: res.requestOptions,
        response: res,
        type: DioExceptionType.badResponse,
      ));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) onUnauthorized?.call();
      throw ApiException.fromDio(e);
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _request('GET', path, query: query);

  Future<dynamic> post(String path, {Object? data}) =>
      _request('POST', path, data: data);

  Future<dynamic> put(String path, {Object? data}) =>
      _request('PUT', path, data: data);

  Future<dynamic> patch(String path, {Object? data}) =>
      _request('PATCH', path, data: data);

  Future<dynamic> delete(String path, {Object? data}) =>
      _request('DELETE', path, data: data);
}
