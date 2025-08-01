import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/session_meta.dart';

class SessionStorageService {
  static const String _key = 'sessions';

  static Future<void> saveSession(SessionMeta session) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getAllSessions();
    existing.add(session);
    final listJson = existing.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_key, listJson);
  }

  static Future<List<SessionMeta>> getAllSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map((item) => SessionMeta.fromJson(jsonDecode(item))).toList();
  }

  static Future<void> clearAllSessions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
