import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_models.dart';

class AuthStorageService {
  static const String _usersMapKey = 'sb_users_db_v2';
  static const String _activeUserKey = 'sb_active_username_v2';

  Future<Map<String, UserProfile>> _loadAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersMapKey);
    if (raw == null || raw.isEmpty) return {};

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final Map<String, UserProfile> users = {};
    decoded.forEach((key, value) {
      users[key] = UserProfile.fromJson(value as Map<String, dynamic>);
    });
    return users;
  }

  Future<void> _saveAllUsers(Map<String, UserProfile> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encodedMap = <String, dynamic>{};
    users.forEach((key, value) {
      encodedMap[key] = value.toJson();
    });
    await prefs.setString(_usersMapKey, jsonEncode(encodedMap));
  }

  Future<UserProfile?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    final activeUsername = prefs.getString(_activeUserKey);
    if (activeUsername == null || activeUsername.isEmpty) return null;

    final users = await _loadAllUsers();
    return users[activeUsername.toLowerCase()];
  }

  Future<({bool ok, String message, UserProfile? user})> register({
    required String username,
    required String password,
  }) async {
    final cleanName = username.trim();
    if (cleanName.length < 3) {
      return (
        ok: false,
        message: 'Login kamida 3 ta belgidan iborat bo‘lishi kerak.',
        user: null,
      );
    }
    if (password.length < 4) {
      return (
        ok: false,
        message: 'Parol kamida 4 ta belgidan iborat bo‘lishi kerak.',
        user: null,
      );
    }

    final users = await _loadAllUsers();
    final key = cleanName.toLowerCase();
    if (users.containsKey(key)) {
      return (
        ok: false,
        message: 'Bu login allaqachon ro‘yxatdan o‘tgan!',
        user: null,
      );
    }

    final newUser = UserProfile(
      username: cleanName,
      password: password,
      hiScore: 0,
      maxLevelReached: 1,
      currentSavedLevel: 1,
      history: [],
    );

    users[key] = newUser;
    await _saveAllUsers(users);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeUserKey, key);

    return (
      ok: true,
      message: 'Ro‘yxatdan o‘tish muvaffaqiyatli!',
      user: newUser,
    );
  }

  Future<({bool ok, String message, UserProfile? user})> login({
    required String username,
    required String password,
  }) async {
    final cleanName = username.trim();
    if (cleanName.isEmpty || password.isEmpty) {
      return (
        ok: false,
        message: 'Login va parolni kiriting.',
        user: null,
      );
    }

    final users = await _loadAllUsers();
    final key = cleanName.toLowerCase();
    final existing = users[key];

    if (existing == null) {
      return (
        ok: false,
        message: 'Bunday foydalanuvchi topilmadi. Avval Register qiling.',
        user: null,
      );
    }

    if (existing.password != password) {
      return (
        ok: false,
        message: 'Parol noto‘g‘ri!',
        user: null,
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeUserKey, key);

    return (
      ok: true,
      message: 'Xush kelibsiz, ${existing.username}!',
      user: existing,
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeUserKey);
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    final users = await _loadAllUsers();
    users[profile.username.toLowerCase()] = profile;
    await _saveAllUsers(users);
  }
}
