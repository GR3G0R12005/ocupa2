import 'package:dio/dio.dart';

/// Excepción normalizada del API. Traduce errores de Dio a mensajes legibles
/// en español para mostrarlos al usuario.
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException(this.message, {this.statusCode});

  /// Construye una ApiException a partir de un DioException, extrayendo el
  /// mensaje que devuelve el backend cuando existe.
  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    final status = res?.statusCode;

    // El backend suele responder { ok:false, error:"...", message:"..." }.
    String? backendMsg;
    final data = res?.data;
    if (data is Map) {
      backendMsg = (data['message'] ?? data['error'] ?? data['msg'])?.toString();
    } else if (data is String && data.isNotEmpty) {
      backendMsg = data;
    }

    if (backendMsg != null && backendMsg.trim().isNotEmpty) {
      return ApiException(backendMsg, statusCode: status);
    }

    // Mensajes por código cuando el backend no da detalle.
    switch (status) {
      case 401:
        return ApiException('Correo o clave incorrectos.', statusCode: 401);
      case 402:
        return ApiException('Pago requerido o rechazado.', statusCode: 402);
      case 403:
        return ApiException('No tienes permiso para esta acción.', statusCode: 403);
      case 404:
        return ApiException('No se encontró el recurso.', statusCode: 404);
      case 409:
        return ApiException('Conflicto: el recurso ya existe o ya fue procesado.',
            statusCode: 409);
      case 422:
        return ApiException('Datos inválidos. Revisa el formulario.', statusCode: 422);
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Tiempo de espera agotado. Revisa tu conexión.');
      case DioExceptionType.connectionError:
        return ApiException('Sin conexión con el servidor.');
      default:
        return ApiException('Ocurrió un error inesperado.', statusCode: status);
    }
  }

  @override
  String toString() => message;
}
