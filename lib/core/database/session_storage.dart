import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class SessionStorage {
  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id';
  static const _roleKey = 'user_role';
  static const _userJsonKey = 'user_profile_json';
  static const _guestIdKey = 'guest_device_id';

  Future<void> saveSession(Map<String, dynamic> userMap) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userJsonKey, jsonEncode(userMap));
    if (userMap['token'] != null) {
      await prefs.setString(_tokenKey, userMap['token'].toString());
    }
    if (userMap['id'] != null) {
      await prefs.setString(_userIdKey, userMap['id'].toString());
    }
    if (userMap['role'] != null) {
      await prefs.setString(_roleKey, userMap['role'].toString());
    }
  }

  Future? getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userJsonKey);
    if (raw == null || raw.isEmpty) return null;
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  Future<String> getOrCreateGuestDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var guestId = prefs.getString(_guestIdKey);
    if (guestId == null || guestId.isEmpty) {
      final rand = Random.secure();
      guestId =
          'guest_${DateTime.now().millisecondsSinceEpoch}_${rand.nextInt(99999)}';
      await prefs.setString(_guestIdKey, guestId);
    }
    return guestId;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userJsonKey);
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_roleKey);
  }
}