part of 'shared.dart';

class Session {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _sessionKey = 'session';
  static const String _userKey = 'user';

  static Future<void> setSession({required String session}) async {
    await _storage.write(key: _sessionKey, value: session);
  }

  static Future<String?> getSession() async {
    return await _storage.read(key: _sessionKey);
  }

  static Future<void> setUser({required UserModel user}) async {
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
  }

  static Future<UserModel?> getUser() async {
    final data = await _storage.read(key: _userKey);

    if(data == null || data.isEmpty) return null;

    return UserModel.fromJson(jsonDecode(data));
  }

  static Future<void> clearSession() async {
    await _storage.delete(key: _sessionKey);
  }

  static Future<bool> isAuthenticated() async {
    var verifySession = await AuthService().verifySession();

    if(verifySession.unauthorized == true) {
      clearSession();
      return false;
    }

    setUser(user: verifySession.data!);
    return true;

    // final session = await getSession();
    // return session != null && session.isNotEmpty;
  }
}