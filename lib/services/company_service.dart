part of 'service.dart';

class CompanyService {
  final String action = '/company';

  Future<ApiReturnValueModel<List<CompanyModel>>> list({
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
      final List<CompanyModel> data = (rawList is Iterable)
          ? rawList
                .map((e) => CompanyModel.fromJson(Map<String, dynamic>.from(e)))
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
      message: result['message']?.toString() ?? 'Failed to fetch companies.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<CompanyModel>> find(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    if (result['status'] == true && result['data'] is Map) {
      return ApiReturnValueModel(
        status: true,
        data: CompanyModel.fromJson(Map<String, dynamic>.from(result['data'])),
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Company not found.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<CompanyModel>> create(CompanyModel company) async {
    final payload = jsonEncode({
      'action': 'create',
      'session': await Session.getSession(),
      'data': company.toPayload(),
    });

    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? CompanyModel.fromJson(Map<String, dynamic>.from(result['data']))
          : company;

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'Company created.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to create company.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<CompanyModel>> update(
    int id,
    CompanyModel company,
  ) async {
    final payload = jsonEncode({
      'action': 'update',
      'session': await Session.getSession(),
      'data': company.toPayload(),
    });

    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: payload,
    );

    if (result['status'] == true) {
      final parsed = result['data'] is Map
          ? CompanyModel.fromJson(Map<String, dynamic>.from(result['data']))
          : company.copyWith(id: id);

      return ApiReturnValueModel(
        status: true,
        data: parsed,
        message: result['message']?.toString() ?? 'Company updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to update company.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final payload = jsonEncode({
      'action': 'delete',
      'session': await Session.getSession(),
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
        message: result['message']?.toString() ?? 'Company moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to delete company.',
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
        message: result['message']?.toString() ?? 'Company restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to restore company.',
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
            result['message']?.toString() ?? 'Company permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message:
          result['message']?.toString() ??
          'Failed to permanently delete company.',
      exception: result['exception'] is Map<String, dynamic>
          ? result['exception']
          : {'status': false},
    );
  }
}