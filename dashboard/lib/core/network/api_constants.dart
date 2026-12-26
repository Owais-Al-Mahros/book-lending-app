class ApiConstants {
  /// Change it at run time if the server is on another machine:
  ///   flutter run -d chrome --dart-define=API_URL=http://192.168.1.5:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static const String login = '/login';
  static const String logout = '/logout';
  static const String user = '/user';
  static const String orders = '/orders';
  static const String books = '/books';
  static const String topBooksReport = '/reports/top-books';
  static const String activityReport = '/reports/activity';
}
