import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/analysis_request.dart';
import '../models/clarity_report.dart';
import '../services/api_client.dart';
import '../services/history_store.dart';
import '../services/n8n_service.dart';
import '../services/settings_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
final apiClientProvider = Provider<ApiClient>((ref) => const ApiClient());
final settingsStoreProvider = Provider<SettingsStore>((ref) => SettingsStore());
final historyStoreProvider = Provider<HistoryStore>((ref) => HistoryStore());
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authServiceProvider).currentUser;
});
final n8nServiceProvider = Provider<N8nService>((ref) {
  return N8nService(ref.watch(apiClientProvider), ref.watch(settingsStoreProvider));
});

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

final historyProvider = AsyncNotifierProvider<HistoryController, List<ClarityReport>>(
  HistoryController.new,
);

class HistoryController extends AsyncNotifier<List<ClarityReport>> {
  @override
  Future<List<ClarityReport>> build() async {
    return ref.watch(historyStoreProvider).load();
  }

  Future<void> add(ClarityReport report) async {
    final store = ref.read(historyStoreProvider);
    await store.add(report);
    state = AsyncData(await store.load());
  }

  Future<void> clear() async {
    final store = ref.read(historyStoreProvider);
    await store.clear();
    state = const AsyncData([]);
  }
}

final analysisProvider =
AsyncNotifierProvider<AnalysisController, ClarityReport?>(AnalysisController.new);

class AnalysisController extends AsyncNotifier<ClarityReport?> {
  @override
  Future<ClarityReport?> build() async => null;

  Future<ClarityReport> run(
      String text, {
        String language = 'en',
        bool includeRewrite = true,
      }) async {
    print("═══════════════════════════════════");
    print("🎮 PROVIDER: Starting analysis");
    print("═══════════════════════════════════");

    state = const AsyncLoading();
    try {
      final svc = ref.read(n8nServiceProvider);
      print("📞 PROVIDER: Calling n8nService.analyze()");

      final report = await svc.analyze(
        AnalysisRequest(text: text, language: language, includeRewrite: includeRewrite),
      );

      print("📥 PROVIDER: Received report from service:");
      print("   ID: ${report.id}");
      print("   Bias Score: ${report.biasScore}");
      print("   Tone: ${report.tone}");
      print("   Emotional Intensity: ${report.emotionalIntensity}");
      print("   Original Text Length: ${report.originalText.length}");
      print("   Neutral Rewrite Length: ${report.neutralRewrite.length}");
      print("   Highlights Count: ${report.highlights.length}");
      print("   Fallacies Count: ${report.fallacies.length}");
      print("   Tips Count: ${report.tips.length}");

      state = AsyncData(report);
      print("✅ PROVIDER: State updated to AsyncData");

      print("💾 PROVIDER: Adding to history");
      await ref.read(historyProvider.notifier).add(report);
      print("✅ PROVIDER: Added to history");

      print("🎁 PROVIDER: Returning report to caller");
      print("═══════════════════════════════════");
      return report;
    } catch (e, st) {
      print("❌ PROVIDER: Error caught:");
      print("   Error: $e");
      print("   Stack: $st");
      print("═══════════════════════════════════");
      state = AsyncError(e, st);
      rethrow;
    }
  }
}