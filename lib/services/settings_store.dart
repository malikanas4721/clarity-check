import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  static const _kReportUrl = 'report_url';
  static const _kAnalyzeUrl = 'analyze_url';
  static const _kRewriteUrl = 'rewrite_url';
  static const _kAuthHeader = 'auth_header';
  static const _kAuthValue = 'auth_value';
  static const _kLang = 'preferred_lang';

  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  // ---------- URLs ----------

  Future<String?> getReportUrl() async {
    final p = await _prefs;
    return p.getString(_kReportUrl);
  }

  /// Default points to local n8n for emulator
  Future<String?> getAnalyzeUrl() async {
    final p = await _prefs;
    return p.getString(_kAnalyzeUrl) ??
        "http://localhost:5678/webhook-test/59e3fd84-5024-4f91-9317-35ce8dbcdc08";
  }

  Future<String?> getRewriteUrl() async {
    final p = await _prefs;
    return p.getString(_kRewriteUrl);
  }

  // ---------- AUTH ----------

  Future<String?> getAuthHeader() async {
    final p = await _prefs;
    return p.getString(_kAuthHeader);
  }

  Future<String?> getAuthValue() async {
    final p = await _prefs;
    return p.getString(_kAuthValue);
  }

  // ---------- LANGUAGE ----------

  Future<String> getPreferredLang() async {
    final p = await _prefs;
    return p.getString(_kLang) ?? 'en';
  }

  // ---------- SETTERS ----------

  Future<void> setUrls({
    required String reportUrl,
    required String analyzeUrl,
    required String rewriteUrl,
  }) async {
    final p = await _prefs;
    await p.setString(_kReportUrl, reportUrl.trim());
    await p.setString(_kAnalyzeUrl, analyzeUrl.trim());
    await p.setString(_kRewriteUrl, rewriteUrl.trim());
  }

  Future<void> setAuthHeader({
    required String header,
    required String value,
  }) async {
    final p = await _prefs;
    await p.setString(_kAuthHeader, header.trim());
    await p.setString(_kAuthValue, value.trim());
  }

  Future<void> setPreferredLang(String lang) async {
    final p = await _prefs;
    await p.setString(_kLang, lang);
  }
}
