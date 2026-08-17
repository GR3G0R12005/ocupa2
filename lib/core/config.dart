/// Configuración global de la aplicación Ocupa2.
class AppConfig {
  AppConfig._();

  /// Base del API oficial de la plataforma.
  static const String apiBaseUrl = 'https://ocupa2.ia3x.com/apix';

  /// Documentación Swagger (para referencia del equipo).
  static const String swaggerUrl = 'https://ocupa2.ia3x.com/apix/docs';

  /// Costo (USD) para publicar una oferta.
  static const double publishFeeUsd = 1.00;

  /// Tarjetas de prueba que expone el API de pagos.
  static const String testCardApproved = '4242424242424242';
  static const String testCardDeclined = '4000000000000002';
}
