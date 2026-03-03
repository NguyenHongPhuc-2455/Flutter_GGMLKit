import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/translation_history_item.dart';

class TranslationHistoryService {
  static const String _key = 'translation_history';

  /// Save translation to history
  Future<void> saveTranslation(TranslationHistoryItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    history.insert(0, item); // Add to beginning

    // Keep only last 100 items
    if (history.length > 100) {
      history.removeRange(100, history.length);
    }

    final jsonList = history.map((h) => h.toJson()).toList();
    await prefs.setString(_key, json.encode(jsonList));
  }

  /// Get all translation history
  Future<List<TranslationHistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);

    if (jsonString == null) return [];

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((j) => TranslationHistoryItem.fromJson(j)).toList();
  }

  /// Clear all history
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
