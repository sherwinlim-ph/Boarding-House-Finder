/// Runtime API configuration injected via --dart-define.
/// OpenStreetMap requires no API key; Gemini API uses GEMINI_API_KEY.
abstract final class EnvConfig {
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  static bool get hasGeminiApiKey => geminiApiKey.trim().isNotEmpty;
}
