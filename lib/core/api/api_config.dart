/// Compile-time configuration.
class ApiConfig {
  const ApiConfig._();

  /// `flutter run --dart-define=USE_FAKES=true` runs the app without a backend.
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  /// Android emulator reaches the host machine through 10.0.2.2.
  static const String baseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api');

  static const Duration timeout = Duration(seconds: 15);
}
