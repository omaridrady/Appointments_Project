class ApiConfig {
  static const requestTimeout = Duration(seconds: 15);

  // The server is localhost, unless another one is given when running the app:
  // flutter run --dart-define=SERVER=https://my-pc.example.ts.net
  static const _server = String.fromEnvironment(
    'SERVER',
    defaultValue: 'http://localhost:5197',
  );
  static const baseUrl = '$_server/api';
}
