import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryEntry {
  final String id;
  final DateTime waktu;
  final String dataRaw;
  final int n;
  final double mean;
  final double sd;
  final double cv;
  final double cs;
  final double ck;
  final List<String> distribusiMemenuhi;
  final List<String> distribusiDiterima;

  const HistoryEntry({
    required this.id,
    required this.waktu,
    required this.dataRaw,
    required this.n,
    required this.mean,
    required this.sd,
    required this.cv,
    required this.cs,
    required this.ck,
    required this.distribusiMemenuhi,
    required this.distribusiDiterima,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'waktu': waktu.toIso8601String(),
        'dataRaw': dataRaw,
        'n': n,
        'mean': mean,
        'sd': sd,
        'cv': cv,
        'cs': cs,
        'ck': ck,
        'distribusiMemenuhi': distribusiMemenuhi,
        'distribusiDiterima': distribusiDiterima,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        id: j['id'],
        waktu: DateTime.parse(j['waktu']),
        dataRaw: j['dataRaw'],
        n: j['n'],
        mean: (j['mean'] as num).toDouble(),
        sd: (j['sd'] as num).toDouble(),
        cv: (j['cv'] as num).toDouble(),
        cs: (j['cs'] as num).toDouble(),
        ck: (j['ck'] as num).toDouble(),
        distribusiMemenuhi: List<String>.from(j['distribusiMemenuhi']),
        distribusiDiterima: List<String>.from(j['distribusiDiterima']),
      );
}

class HistoryManager {
  static const _key = 'hidrologi_history';
  static const _max = 50;

  static Future<List<HistoryEntry>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw
        .map((s) => HistoryEntry.fromJson(jsonDecode(s)))
        .toList()
        .reversed
        .toList();
  }

  static Future<void> save(HistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.add(jsonEncode(entry.toJson()));
    if (raw.length > _max) raw.removeAt(0);
    await prefs.setStringList(_key, raw);
  }

  static Future<void> delete(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.removeWhere((s) => (jsonDecode(s) as Map)['id'] == id);
    await prefs.setStringList(_key, raw);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}