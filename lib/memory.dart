import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class NXTRMemory {
  static const String key = 'nxtr_conversations';

  Future<List>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);

    if (data == null) return [];

    return List>.from(
      jsonDecode(data),
    );
  }

  Future<void> save(
    List> messages,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(messages));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
