/// Run with mock data (no server needed):
///   flutter run -d chrome --dart-define=USE_MOCK=true
const bool useMockData = bool.fromEnvironment('USE_MOCK', defaultValue: false);
