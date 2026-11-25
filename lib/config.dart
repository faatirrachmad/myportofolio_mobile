/// Base URL Django REST Framework backend.
/// Override with --dart-define=API_BASE_URL=https://your-backend.example
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);
