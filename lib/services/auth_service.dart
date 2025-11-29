import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/crypto_util.dart';

class AuthService {
  // Ambil semua user (map) dari SharedPreferences
  static Future<Map<String, dynamic>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString("users") ?? "{}";
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded;
    } catch (e) {
      return {};
    }
  }

  // Simpan map users ke SharedPreferences
  static Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("users", jsonEncode(users));
  }

  /// Register 
  static Future<String> register({
    required String username,
    required String password,
  }) async {
    if (username.isEmpty || password.isEmpty) {
      return "Username dan password harus diisi.";
    }

    if (password.length < 6) {
      return "Password minimal 6 karakter.";
    }

    final users = await _getUsers();

    if (users.containsKey(username)) {
      return "Username sudah digunakan.";
    }

    final salt = CryptoUtil.generateSalt();
    final hash = CryptoUtil.hashPassword(password, salt);

    users[username] = {"salt": salt, "hash": hash};

    await _saveUsers(users);

    // Tidak auto-login sesuai permintaan Anda
    return "success";
  }

  /// Login 
  static Future<String> login({
    required String username,
    required String password,
  }) async {
    if (username.isEmpty || password.isEmpty) {
      return "Username dan password harus diisi.";
    }

    final users = await _getUsers();

    if (!users.containsKey(username)) {
      return "Username tidak terdaftar.";
    }

    final userData = users[username];
    if (userData == null || userData is! Map) {
      return "Data user rusak.";
    }

    final salt = userData["salt"] as String? ?? "";
    final storedHash = userData["hash"] as String? ?? "";
    final inputHash = CryptoUtil.hashPassword(password, salt);

    if (storedHash != inputHash) {
      return "Password salah.";
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("currentUser", username);

    return "success";
  }

  /// Logout: hapus currentUser
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("currentUser");
  }

  
  static Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("currentUser");
  }

  // AVATAR MANAGEMENT (per-user)
  
  static Future<Map<String, dynamic>> _getAvatarsMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString("avatars") ?? "{}";
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded;
    } catch (e) {
      return {};
    }
  }

  static Future<void> _saveAvatarsMap(Map<String, dynamic> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("avatars", jsonEncode(map));
  }

  /// Set avatar for user
  static Future<void> setAvatarForUser(String username, String base64Image) async {
    final map = await _getAvatarsMap();
    map[username] = base64Image;
    await _saveAvatarsMap(map);
  }

  /// Get avatar for user 
  static Future<String?> getAvatarForUser(String username) async {
    final map = await _getAvatarsMap();
    final val = map[username];
    if (val == null) return null;
    return val.toString();
  }

  /// Hapus avatar for user
  static Future<void> removeAvatarForUser(String username) async {
    final map = await _getAvatarsMap();
    if (map.containsKey(username)) {
      map.remove(username);
      await _saveAvatarsMap(map);
    }
  }
}
