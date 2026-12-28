part of 'service.dart';

class AuthService {
  String action = "/auth";
  static Future<ApiReturnValueModel<UserModel>>? _inFlightRefresh;

  Future<ApiReturnValueModel<UserModel>> login(
    String username,
    String password,
  ) async {
    var result = await ApiService().exec(
      action + ('/login'),
      HttpMethod.POST,
      skipAuthRefresh: true,
      param: jsonEncode(<String, String>{
        "username": username,
        "password": password,
        "device_name": "backoffice-flutter",
      }),
    );

    if (result['status'] == true) {
      UserModel data = UserModel.fromJson(result['data']);

      await Session.setSession(session: result['session']);
      final refreshToken = result['refresh_token']?.toString().trim() ?? '';
      if (refreshToken.isNotEmpty) {
        await Session.setRefreshToken(refreshToken: refreshToken);
      }

      return ApiReturnValueModel(data: data);
    } else {
      return ApiReturnValueModel(
        message: (result['message'].toString().toLowerCase() == 'unauthorized')
            ? "Invalid Credential"
            : (result['message'] ?? 'Internal Server Error'),
        exception: result['exception'] ?? {"status": false},
      );
    }
  }

  Future<ApiReturnValueModel<UserModel>> refreshSession() async {
    if (_inFlightRefresh != null) {
      return _inFlightRefresh!;
    }

    final future = _performRefreshSession();
    _inFlightRefresh = future;
    try {
      return await future;
    } finally {
      _inFlightRefresh = null;
    }
  }

  Future<ApiReturnValueModel<UserModel>> _performRefreshSession() async {
    final refreshToken = await Session.getRefreshToken();
    if (refreshToken == null || refreshToken.trim().isEmpty) {
      await Session.clearSession();
      return ApiReturnValueModel(
        unauthorized: true,
        message: 'Please login again to verify your credentials.',
        exception: {"status": false},
      );
    }

    final result = await ApiService().exec(
      action + '/refresh',
      HttpMethod.POST,
      skipAuthRefresh: true,
      param: jsonEncode(<String, String>{
        'refresh_token': refreshToken.trim(),
        'device_name': 'backoffice-flutter',
      }),
    );

    if (result['status'] == true &&
        result['session'] != null &&
        result['session'].toString().trim().isNotEmpty) {
      await Session.setSession(session: result['session'].toString().trim());
      final newRefreshToken = result['refresh_token']?.toString().trim() ?? '';
      if (newRefreshToken.isNotEmpty) {
        await Session.setRefreshToken(refreshToken: newRefreshToken);
      }

      UserModel? data;
      if (result['data'] is Map<String, dynamic>) {
        data = UserModel.fromJson(result['data'] as Map<String, dynamic>);
        await Session.setUser(user: data);
      } else {
        data = await Session.getUser();
      }

      return ApiReturnValueModel(unauthorized: false, data: data);
    } else {
      await Session.clearSession();
      return ApiReturnValueModel(
        unauthorized: true,
        message: result['message']?.toString() ?? 'Session expired. Please sign in again.',
        exception: result['exception'] ?? {"status": false},
      );
    }
  }

  Future<ApiReturnValueModel<UserModel>> verifySession() async {
    var session = await Session.getSession();
    bool isAuthenticated = session != null && session.isNotEmpty;

    if (!isAuthenticated) {
      return ApiReturnValueModel(
        unauthorized: true,
        message: 'Please login again to verify your credentials.',
        exception: {"status": false},
      );
    }

    var result = await ApiService().exec(
      action + ('/verify-session'),
      HttpMethod.POST,
      skipAuthRefresh: true,
      param: jsonEncode(<String, String?>{'session': session}),
    );

    if (result['status'] == true) {
      UserModel data = UserModel.fromJson(result['data']);
      return ApiReturnValueModel(unauthorized: false, data: data);
    } else {
      return ApiReturnValueModel(
        unauthorized: true,
        message: (result['message'].toString().toLowerCase() == 'unauthorized')
            ? "Invalid Credential"
            : (result['message'] ?? 'Internal Server Error'),
        exception: result['exception'] ?? {"status": false},
      );
    }
  }

  Future<ApiReturnValueModel<List<SessionModel>>> getActiveSessions() async {
    final session = await Session.getSession();
    if (session == null || session.trim().isEmpty) {
      return ApiReturnValueModel(
        unauthorized: true,
        message: 'Please login again to verify your credentials.',
        exception: {"status": false},
      );
    }

    final result = await ApiService().exec(
      '/sessions',
      HttpMethod.GET,
      queryParameter: {'session': session.trim()},
      customHeaders: {'X-SESSION-KEY': session.trim()},
    );

    if (result['status'] == true && result['data'] is List) {
      final list = (result['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => SessionModel.fromJson(e))
          .toList();
      return ApiReturnValueModel(data: list);
    }

    return ApiReturnValueModel(
      message: result['message']?.toString() ?? 'Unable to load active sessions.',
      exception: result['exception'] ?? {"status": false},
    );
  }

  Future<ApiReturnValueModel<bool>> revokeSession(int id) async {
    final session = await Session.getSession();
    final result = await ApiService().exec(
      '/sessions/$id',
      HttpMethod.POST,
      customHeaders: session != null && session.trim().isNotEmpty
          ? {'X-SESSION-KEY': session.trim()}
          : null,
      param: jsonEncode(<String, String?>{'session': session}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        data: true,
        message: result['message']?.toString() ?? 'Device session revoked.',
      );
    }

    return ApiReturnValueModel(
      message: result['message']?.toString() ?? 'Unable to revoke session.',
      exception: result['exception'] ?? {"status": false},
    );
  }

  Future<ApiReturnValueModel<int>> revokeOtherSessions() async {
    final session = await Session.getSession();
    final result = await ApiService().exec(
      '/sessions/revoke-others',
      HttpMethod.POST,
      customHeaders: session != null && session.trim().isNotEmpty
          ? {'X-SESSION-KEY': session.trim()}
          : null,
      param: jsonEncode(<String, String?>{'session': session}),
    );

    if (result['status'] == true) {
      final revoked = int.tryParse(result['revoked']?.toString() ?? '') ?? 0;
      return ApiReturnValueModel(
        data: revoked,
        message: result['message']?.toString() ?? 'All other sessions revoked.',
      );
    }

    return ApiReturnValueModel(
      message: result['message']?.toString() ?? 'Unable to revoke other sessions.',
      exception: result['exception'] ?? {"status": false},
    );
  }

  Future<ApiReturnValueModel<UserModel>> logout() async {
    var session = await Session.getSession();
    var refreshToken = await Session.getRefreshToken();
    var result = await ApiService().exec(
      action + ('/logout'),
      HttpMethod.POST,
      skipAuthRefresh: true,
      param: jsonEncode(<String, String?>{
        'session': session,
        if (refreshToken != null && refreshToken.trim().isNotEmpty)
          'refresh_token': refreshToken.trim(),
      }),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(message: result['message'] ?? 'Successfully logged out!');
    } else {
      return ApiReturnValueModel(
        message: (result['message'].toString().toLowerCase() == 'unauthorized')
            ? "Invalid Credential"
            : (result['message'] ?? 'Internal Server Error'),
        exception: result['exception'] ?? {"status": false},
      );
    }
  }
}
