class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL', defaultValue: 'https://qlic-backend-api.onrender.com',
  );

  static const String privacyPolicyUrl =
      'https://www.privacypolicies.com/live/b9a92576-c829-4e85-8373-98458951d5ca';
}