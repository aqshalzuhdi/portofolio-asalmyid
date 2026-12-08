part of 'service.dart';

class AuthService {
  String action = "/auth";

  Future<ApiReturnValueModel<UserModel>> login(
    String username,
    String password,
  ) async {
    var result = await ApiService().exec(
      action + ('/login'),
      HttpMethod.POST,
      param: jsonEncode(<String, String>{
        "username": username,
        "password": password,
      }),
    );

    if (result['status']) {
      UserModel data = UserModel.fromJson(result['data']);

      await Session.setSession(session: result['session']);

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
      param: jsonEncode(<String, String?>{'session': session}),
    );

    if (result['status']) {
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

  Future<ApiReturnValueModel<UserModel>> logout() async {
    var session = await Session.getSession();
    var result = await ApiService().exec(
      action + ('/logout'),
      HttpMethod.POST,
      param: jsonEncode(<String, String?>{'session': session}),
    );

    if (result['status']) {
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
