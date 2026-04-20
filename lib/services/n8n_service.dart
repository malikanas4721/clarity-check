import 'dart:math';

import '../models/analysis_request.dart';
import '../models/clarity_report.dart';
import 'api_client.dart';
import 'settings_store.dart';
import 'local_analyzer.dart';

class N8nService {
  final ApiClient _client;
  final SettingsStore _settings;

  N8nService(this._client, this._settings);

  Future<ClarityReport> analyze(AnalysisRequest req) async {
    print("═══════════════════════════════════");
    print("🚀 STARTING ANALYSIS");
    print("═══════════════════════════════════");

    try {
      final analyzeUrl = await _settings.getAnalyzeUrl();
      print("🔗 URL: $analyzeUrl");

      // 🧪 Demo fallback if backend missing
      if (analyzeUrl == null || analyzeUrl.trim().isEmpty) {
        print("⚠️ No URL, using local analyzer");
        return _ensureId(LocalAnalyzer.analyze(req), req);
      }

      print("📤 SENDING REQUEST:");
      print("   Text: ${req.text.substring(0, min(50, req.text.length))}...");
      print("   Language: ${req.language}");

      // 🔥 THIS is the actual webhook call
      final json = await _client.postJson(
        Uri.parse(analyzeUrl),
        body: {
          'text': req.text,
          'language': req.language,
        },
        headers: await _buildHeaders(),
      );

      print("📥 RECEIVED RESPONSE:");
      print("   Type: ${json.runtimeType}");
      print("   Keys: ${json.keys.toList()}");
      print("   Full JSON: $json");

      // 🔹 Extract actual data based on n8n structure
      Map<String, dynamic> reportData;

      if (json.containsKey('data')) {
        print("✅ Extracting from 'data' field");
        reportData = json['data'] as Map<String, dynamic>;
      } else if (json.containsKey('result')) {
        print("✅ Extracting from 'result' field");
        reportData = json['result'] as Map<String, dynamic>;
      } else {
        print("✅ Using direct response");
        reportData = json;
      }

      print("📊 REPORT DATA:");
      print("   Keys: ${reportData.keys.toList()}");
      print("   biasScore: ${reportData['biasScore']} (${reportData['biasScore'].runtimeType})");
      print("   tone: ${reportData['tone']}");
      print("   emotionalIntensity: ${reportData['emotionalIntensity']}");

      // 🔹 Convert response → ClarityReport
      print("🔄 Creating ClarityReport...");
      final report = ClarityReport.fromJson(reportData);

      print("✅ REPORT CREATED SUCCESSFULLY:");
      print("   ID: ${report.id}");
      print("   Bias Score: ${report.biasScore}");
      print("   Tone: ${report.tone}");
      print("   Emotional Intensity: ${report.emotionalIntensity}");
      print("   Original Text Length: ${report.originalText.length}");
      print("   Highlights: ${report.highlights.length}");
      print("   Fallacies: ${report.fallacies.length}");
      print("   Rewrite Length: ${report.neutralRewrite.length}");
      print("═══════════════════════════════════");

      return _ensureId(report, req);

    } catch (e, s) {
      print("═══════════════════════════════════");
      print('❌ ERROR IN N8N SERVICE:');
      print('   Error: $e');
      print('   Type: ${e.runtimeType}');
      print('   Stack: $s');
      print("═══════════════════════════════════");

      // 🛟 Safety fallback so demo never breaks
      return _ensureId(LocalAnalyzer.analyze(req), req);
    }
  }

  Future<Map<String, String>> _buildHeaders() async {
    final header = await _settings.getAuthHeader();
    final value = await _settings.getAuthValue();

    if (header == null || value == null) return const {};
    if (header.trim().isEmpty || value.trim().isEmpty) return const {};

    return {header.trim(): value.trim()};
  }

  ClarityReport _ensureId(ClarityReport r, AnalysisRequest req) {
    if (r.id.isNotEmpty) return r;

    final id = _stableId(req.text);
    return ClarityReport(
      id: id,
      createdAt: r.createdAt,
      originalText: r.originalText.isEmpty ? req.text : r.originalText,
      language: r.language.isEmpty ? req.language : r.language,
      sentimentLabel: r.sentimentLabel,
      sentimentScore: r.sentimentScore,
      tone: r.tone,
      emotionalIntensity: r.emotionalIntensity,
      biasScore: r.biasScore,
      highlights: r.highlights,
      fallacies: r.fallacies,
      neutralRewrite: r.neutralRewrite,
      tips: r.tips,
    );
  }

  String _stableId(String text) {
    final seed = text.trim().toLowerCase();
    final hash =
    seed.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) & 0x7fffffff);
    final rnd = Random(hash);

    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(10, (_) => chars[rnd.nextInt(chars.length)]).join();
  }
}