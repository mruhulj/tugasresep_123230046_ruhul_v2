import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _loggedInKey = 'logged_in_user';

  static Future<bool> register(
      String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersRaw = prefs.getStringList(_usersKey) ?? [];

    // Check if username already exists
    for (final userEntry in usersRaw) {
      final parts = userEntry.split('||');
      if (parts[0] == username) {
        return false; // username already taken
      }
    }

    usersRaw.add('$username||$password');
    await prefs.setStringList(_usersKey, usersRaw);
    return true;
  }

  static Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersRaw = prefs.getStringList(_usersKey) ?? [];

    for (final userEntry in usersRaw) {
      final parts = userEntry.split('||');
      if (parts[0] == username && parts[1] == password) {
        await prefs.setString(_loggedInKey, username);
        return true;
      }
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
  }

  static Future<String?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loggedInKey);
  }

  static Future<bool> isLoggedIn() async {
    final user = await getLoggedInUser();
    return user != null;
  }
}
