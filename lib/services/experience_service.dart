part of 'service.dart';

class ExperienceService {
  final String action = '/work-experience';

  Future<ApiReturnValueModel<List<ExperienceModel>>> list({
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
      'with': 'company',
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
      final List<ExperienceModel> data = (rawList is Iterable)
          ? rawList
                .map(
                  (e) =>
                      ExperienceModel.fromJson(Map<String, dynamic>.from(e)),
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
      message: result['message']?.toString() ?? 'Failed to fetch experiences.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<ExperienceModel>> find(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'with': 'company',
      },
    );

    if (result['status'] == true && result['data'] is Map) {
      return ApiReturnValueModel(
        status: true,
        data: ExperienceModel.fromJson(
          Map<String, dynamic>.from(result['data']),
        ),
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Experience not found.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<ExperienceModel>> create(
    ExperienceModel experience,
  ) async {
    final payload = jsonEncode({
      'action': 'create',
      'session': await Session.getSession(),
      'data': experience.toPayload(),
    });

    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? ExperienceModel.fromJson(Map<String, dynamic>.from(result['data']))
          : experience;

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'Experience created.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to create experience.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<ExperienceModel>> update(
    int id,
    ExperienceModel experience,
  ) async {
    final payload = jsonEncode({
      'action': 'update',
      'session': await Session.getSession(),
      'data': experience.toPayload(),
    });

    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? ExperienceModel.fromJson(Map<String, dynamic>.from(result['data']))
          : experience.copyWith(id: id);

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'Experience updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to update experience.',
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
        message: result['message']?.toString() ?? 'Experience moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to delete experience.',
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
        message: result['message']?.toString() ?? 'Experience restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to restore experience.',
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
        message:
            result['message']?.toString() ?? 'Experience permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message:
          result['message']?.toString() ??
          'Failed to permanently delete experience.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }
}