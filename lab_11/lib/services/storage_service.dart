import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_item.dart';

class StorageService {
  // Ключи строго из условия задания LW11
  static const String _themeKey = 'app_theme_dark_mode';
  static const String _usernameKey = 'user_display_name';
  static const String _notesKey = 'saved_notes';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // 1. Dark Mode (bool) с фоллбэком ?? false (Лекция 11, Слайд 3)
  bool getDarkMode() {
    return _prefs.getBool(_themeKey) ?? false;
  }

  Future<bool> setDarkMode(bool isDark) async {
    return await _prefs.setBool(_themeKey, isDark);
  }

  // 2. Username (String) с фоллбэком ?? 'Guest User' (Лекция 11, Слайд 3)
  String getUsername() {
    return _prefs.getString(_usernameKey) ?? 'Guest User';
  }

  Future<bool> setUsername(String name) async {
    final cleanName = name.trim();
    return await _prefs.setString(
      _usernameKey,
      cleanName.isEmpty ? 'Guest User' : cleanName,
    );
  }

  // 3. Список заметок: jsonEncode и jsonDecode (Лекция 11, Слайд 4)
  List<NoteItem> getNotes() {
    final String? rawJson = _prefs.getString(_notesKey);
    if (rawJson == null || rawJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(rawJson);
      return decoded
          .map((item) => NoteItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveNotes(List<NoteItem> notes) async {
    final String jsonString = jsonEncode(
      notes.map((n) => n.toJson()).toList(),
    );
    return await _prefs.setString(_notesKey, jsonString);
  }
}