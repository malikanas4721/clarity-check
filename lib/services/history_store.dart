import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/clarity_report.dart';

class HistoryStore {
  static const _kHistory = 'history_v1';
  static const _kLimit = 50;

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<List<ClarityReport>> load() async {
    final p = await _prefs;
    final raw = p.getStringList(_kHistory) ?? const <String>[];
    return raw.map((s) => ClarityReport.fromJson(jsonDecode(s))).toList().reversed.toList();
  }

  Future<void> add(ClarityReport report) async {
    final p = await _prefs;
    final current = p.getStringList(_kHistory) ?? <String>[];
    current.add(jsonEncode(report.toJson()));
    final trimmed = current.length > _kLimit ? current.sublist(current.length - _kLimit) : current;
    await p.setStringList(_kHistory, trimmed);
  }

  Future<void> clear() async {
    await (await _prefs).remove(_kHistory);
  }
}
