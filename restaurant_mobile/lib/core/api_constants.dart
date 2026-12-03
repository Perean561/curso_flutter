class ApiConstants {
  // Usa localhost:8082 con "adb reverse tcp:8082 tcp:8082" en celular físico,
  // o cambia a "http://10.0.2.2:8082" si usas el emulador de Android.
  static const String baseUrl = 'https://restaurant-backend-9qk0.onrender.com';

  // Endpoints de Autenticación
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String users = '$baseUrl/auth/users';

  // Endpoints de Catálogos y Maestro-Detalle
  static const String tables = '$baseUrl/tables';
  static const String dishes = '$baseUrl/dishes';
  static const String orders = '$baseUrl/orders';

  // Configuración Cloudinary (Nube de Imágenes)
  static const String cloudinaryCloudName = 'yt9qkt3v';
  static const String cloudinaryUploadPreset = 'restaurant_preset';
}