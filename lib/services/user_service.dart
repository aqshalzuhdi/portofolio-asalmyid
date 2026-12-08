part of 'service.dart';

class UserService {
  final String action = '/user';

  Future<ApiReturnValueModel<List<UserModel>>> list({
    String page = '1',
    String perPage = '10',
    String? search,
    bool onlyTrashed = false,
  }) async {
    final queryParams = <String, dynamic>{
      'session': await Session.getSession(),
      'page': page,
      'per_page': perPage,
      'sort': '-id',
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (onlyTrashed) 'only_trashed': 'true',
    };

    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: queryParams,
    );

    if (result['status'] == true) {
      final rawList = result['data'];
      final List<UserModel> data = (rawList is Iterable)
          ? rawList
                .map(
                  (e) => UserModel.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : [];

      final meta = result['meta'] is Map<String, dynamic>
          ? ApiReturnValuePaginateModel.fromJson(result['meta'])
          : null;

      return ApiReturnValueModel(
        status: true,
        data: data,
        recordsTotal: Utils.toIntSafe(result['recordsTotal']) ?? data.length,
        recordsFiltered:
            Utils.toIntSafe(result['recordsFiltered']) ?? data.length,
        meta: meta,
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to fetch users.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<UserModel>> find(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    if (result['status'] == true && result['data'] is Map) {
      return ApiReturnValueModel(
        status: true,
        data: UserModel.fromJson(
          Map<String, dynamic>.from(result['data']),
        ),
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'User not found.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<UserModel>> create(
    UserModel user, {
    required String password,
  }) async {
    final payload = jsonEncode({
      'action': 'create',
      'session': await Session.getSession(),
      'data': user.toPayload(password: password),
    });

    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(result['data']))
          : user;

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'User created.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to create user.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<UserModel>> update(
    int id,
    UserModel user, {
    String? password,
  }) async {
    final payload = jsonEncode({
      'action': 'update',
      'session': await Session.getSession(),
      'data': user.toPayload(password: password),
    });

    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? UserModel.fromJson(Map<String, dynamic>.from(result['data']))
          : user.copyWith(id: id);

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'User updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to update user.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final payload = jsonEncode({
      'action': 'delete',
      'session': await Session.getSession(),
      'id': id,
    });

    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message']?.toString() ?? 'User moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to delete user.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> restore(int id) async {
    final payload = jsonEncode({'session': await Session.getSession()});

    final result = await ApiService().exec(
      '$action/$id/restore',
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message']?.toString() ?? 'User restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to restore user.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> forceDelete(int id) async {
    final payload = jsonEncode({'session': await Session.getSession()});

    final result = await ApiService().exec(
      '$action/$id/force-delete',
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message']?.toString() ?? 'User permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message:
          result['message']?.toString() ?? 'Failed to permanently delete user.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }
}