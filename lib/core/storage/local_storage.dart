import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const _userIdKey = 'user_id';
  static const _userNameKey = 'user_name';
  static const _roleKey = 'role';
  static const _serverIpKey = 'server_ip';

static Future<void> saveServerIp(String ip) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_serverIpKey, ip);
}

static Future<String?> getServerIp() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_serverIpKey);
}

static Future<void> saveUser({
    required String id,
    required String name,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, id);
    await prefs.setString(_userNameKey, name);
    await prefs.setString(_roleKey, role);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}