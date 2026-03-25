/// API configuration constants
class ApiConfig {
  // ⚠ Update this with your FastAPI backend URL
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator
  // static const String baseUrl = 'http://localhost:8000/api'; // iOS simulator / web

  static const Duration timeout = Duration(seconds: 15);

  // Endpoints
  static const String signup = '/auth/signup';
  static const String login = '/auth/login';
  static const String hospitalData = '/data/hospital-data';
  static const String waterData = '/data/water-data';
  static const String dashboard = '/dashboard';
  static const String predict = '/predictions/predict';
  static const String predictions = '/predictions';
  static const String alerts = '/alerts';
}
