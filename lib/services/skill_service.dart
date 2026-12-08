part of 'service.dart';

class SkillService {
  final String action = '/skill';

  Future<ApiReturnValueModel<List<SkillModel>>> list({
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
      final List<SkillModel> data = (rawList is Iterable)
          ? rawList
                .map(
                  (e) => SkillModel.fromJson(Map<String, dynamic>.from(e)),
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
      message: result['message']?.toString() ?? 'Failed to fetch skills.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<SkillModel>> find(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    if (result['status'] == true && result['data'] is Map) {
      return ApiReturnValueModel(
        status: true,
        data: SkillModel.fromJson(
          Map<String, dynamic>.from(result['data']),
        ),
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Skill not found.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<SkillModel>> create(SkillModel skill) async {
    final payload = jsonEncode({
      'action': 'create',
      'session': await Session.getSession(),
      'data': skill.toPayload(),
    });

    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? SkillModel.fromJson(Map<String, dynamic>.from(result['data']))
          : skill;

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'Skill created.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to create skill.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<SkillModel>> update(
    int id,
    SkillModel skill,
  ) async {
    final payload = jsonEncode({
      'action': 'update',
      'session': await Session.getSession(),
      'data': skill.toPayload(),
    });

    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? SkillModel.fromJson(Map<String, dynamic>.from(result['data']))
          : skill.copyWith(id: id);

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'Skill updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to update skill.',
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
        message: result['message']?.toString() ?? 'Skill moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to delete skill.',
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
        message: result['message']?.toString() ?? 'Skill restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to restore skill.',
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
        message: result['message']?.toString() ?? 'Skill permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message:
          result['message']?.toString() ??
          'Failed to permanently delete skill.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }
}