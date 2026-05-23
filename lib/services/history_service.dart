import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';

class HistoryService {
  static const _key = 'history';

  static Future<List<HistoryItem>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];

    final List list = jsonDecode(jsonString);
    return list.map((e) => HistoryItem.fromJson(e)).toList();
  }

  static Future<void> saveHistory(HistoryItem item) async {
    final list = await loadHistory();
    list.insert(0, item);
    await _saveAll(list);
  }

  // ✅ เพิ่มเมธอดนี้กลับมา
  static Future<void> deleteHistory(int index) async {
    final list = await loadHistory();
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      await _saveAll(list);
    }
  }

  static Future<void> _saveAll(List<HistoryItem> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}
