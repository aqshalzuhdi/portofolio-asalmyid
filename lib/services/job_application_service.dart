part of 'service.dart';

class JobApplicationService {
  final String action = '/job-application';

  Future<ApiReturnValueModel<List<JobApplicationModel>>> list({
    String page = '1',
    String perPage = '6',
    String? search,
    String? gateStatus,
    bool onlyTrashed = false,
  }) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'page': page,
        'per_page': perPage,
        'sort': '-id',
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (gateStatus != null && gateStatus.trim().isNotEmpty)
          'filter[activity_status]': gateStatus.trim(),
        if (onlyTrashed) 'only_trashed': 'true',
      },
    );

    if (result['status'] == true && result['data'] is Iterable) {
      final data = (result['data'] as Iterable)
          .map(
            (e) => JobApplicationModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();

      return ApiReturnValueModel(
        status: true,
        data: data,
        recordsTotal: Utils.toIntSafe(result['recordsTotal']) ?? data.length,
        recordsFiltered:
            Utils.toIntSafe(result['recordsFiltered']) ?? data.length,
        meta: result['meta'] is Map<String, dynamic>
            ? ApiReturnValuePaginateModel.fromJson(result['meta'])
            : null,
      );
    }

    return ApiReturnValueModel(
      message: result['message'] ?? 'Internal server error',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationModel>> find({
    required String id,
    bool onlyTrashed = false,
  }) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        if (onlyTrashed) 'only_trashed': 'true',
      },
    );

    if (result['status'] == true && result['data'] is Map) {
      final data = JobApplicationModel.fromJson(
        Map<String, dynamic>.from(result['data']),
      );
      return ApiReturnValueModel(status: true, data: data);
    }

    if (result['status'] == true && result['data'] == null) {
      final notFound = ApiService.buildErrorResponse(
        type: 'HttpException',
        title: '404 Data Not Found',
        subTitle: 'No job application detail found',
        message: 'Job application detail data is currently empty.',
        endpoint: '$action/$id',
        statusCode: 404,
        osError: 'Empty dataset returned from $action/$id',
      );

      return ApiReturnValueModel(
        message: notFound['message'],
        exception: notFound['exception'],
      );
    }

    return ApiReturnValueModel(
      message: result['message'] ?? 'Internal server error',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationModel>> create(
    JobApplicationModel payload,
  ) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'create',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Job application created.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to create job application.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationModel>> update(
    int id,
    JobApplicationModel payload,
  ) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'update',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Job application updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to update job application.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'delete',
        'session': await Session.getSession(),
      }),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Job application moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to delete job application.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> restore(int id) async {
    final result = await ApiService().exec(
      '$action/$id/restore',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Job application restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to restore job application.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> forceDelete(int id) async {
    final result = await ApiService().exec(
      '$action/$id/force-delete',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Job application permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message:
          ApiService()._extractErrorMessage(result, fallback: 'Failed to permanently delete job application.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> markApplied(
    int id, {
    String gateStatus = 'APPLIED',
  }) async {
    final upper = gateStatus.trim().toUpperCase();
    final isSkipped = upper == 'SKIPPED' || upper == 'SKIPPED_PRE_APPLY' || upper == '17';
    final statusId = isSkipped ? 17 : 1;
    final result = await ApiService().exec(
      isSkipped ? '$action/$id/skip' : '$action/$id/mark-applied',
      HttpMethod.POST,
      param: jsonEncode({
        'session': await Session.getSession(),
        'status': statusId,
      }),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ??
            (isSkipped
                ? 'Job marked as skipped.'
                : 'Job marked as applied.'),
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to update job gate status.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
  }
}

class JobApplicationActivityService {
  final String action = '/job-application/activity';

  Future<ApiReturnValueModel<List<JobApplicationActivityModel>>> list({
    String page = '1',
    String perPage = '50',
    int? jobApplicationId,
    String? search,
    bool onlyTrashed = false,
  }) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'page': page,
        'per_page': perPage,
        'sort': '-id',
        if (jobApplicationId != null)
          'filter[job_application_id]': jobApplicationId.toString(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (onlyTrashed) 'only_trashed': 'true',
      },
    );

    if (result['status'] == true && result['data'] is Iterable) {
      final data = (result['data'] as Iterable)
          .map(
            (e) => JobApplicationActivityModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();

      return ApiReturnValueModel(
        status: true,
        data: data,
        recordsTotal: Utils.toIntSafe(result['recordsTotal']) ?? data.length,
        recordsFiltered:
            Utils.toIntSafe(result['recordsFiltered']) ?? data.length,
        meta: result['meta'] is Map<String, dynamic>
            ? ApiReturnValuePaginateModel.fromJson(result['meta'])
            : null,
      );
    }

    return ApiReturnValueModel(
      message: result['message'] ?? 'Internal server error',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationActivityModel>> create(
    JobApplicationActivityModel payload,
  ) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'create',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationActivityModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Activity added.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message:ApiService()._extractErrorMessage(result, fallback:  'Failed to add activity.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationActivityModel>> update(
    int id,
    JobApplicationActivityModel payload,
  ) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'update',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationActivityModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Activity updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to update activity.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'delete',
        'session': await Session.getSession(),
      }),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Activity moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to delete activity.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> restore(int id) async {
    final result = await ApiService().exec(
      '$action/$id/restore',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Activity restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to restore activity.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> forceDelete(int id) async {
    final result = await ApiService().exec(
      '$action/$id/force-delete',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Activity permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback:  'Failed to permanently delete activity.'),
      exception: result['exception'] ?? {'status': false},
    );
  }
}

class JobApplicationSectionService {
  final String action = '/job-application/section';

  Future<ApiReturnValueModel<List<JobApplicationSectionModel>>> list({
    String page = '1',
    String perPage = '50',
    int? jobApplicationId,
    String? search,
    bool onlyTrashed = false,
  }) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'page': page,
        'per_page': perPage,
        'sort': 'display_order',
        if (jobApplicationId != null)
          'filter[job_application_id]': jobApplicationId.toString(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (onlyTrashed) 'only_trashed': 'true',
      },
    );

    if (result['status'] == true && result['data'] is Iterable) {
      final data = (result['data'] as Iterable)
          .map(
            (e) => JobApplicationSectionModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();

      return ApiReturnValueModel(
        status: true,
        data: data,
        recordsTotal: Utils.toIntSafe(result['recordsTotal']) ?? data.length,
        recordsFiltered:
            Utils.toIntSafe(result['recordsFiltered']) ?? data.length,
        meta: result['meta'] is Map<String, dynamic>
            ? ApiReturnValuePaginateModel.fromJson(result['meta'])
            : null,
      );
    }

    return ApiReturnValueModel(
      message: result['message'] ??  'Internal server error',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationSectionModel>> create(
    JobApplicationSectionModel payload,
  ) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'create',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationSectionModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Section created.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to create section.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationSectionModel>> update(
    int id,
    JobApplicationSectionModel payload,
  ) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'update',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationSectionModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Section updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to update section.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'delete',
        'session': await Session.getSession(),
      }),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Section moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to delete section.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> restore(int id) async {
    final result = await ApiService().exec(
      '$action/$id/restore',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Section restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to restore section.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> forceDelete(int id) async {
    final result = await ApiService().exec(
      '$action/$id/force-delete',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Section permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to permanently delete section.'),
      exception: result['exception'] ?? {'status': false},
    );
  }
}

class JobApplicationSectionItemService {
  final String action = '/job-application/section/item';

  Future<ApiReturnValueModel<List<JobApplicationSectionItemModel>>> list({
    String page = '1',
    String perPage = '100',
    int? jobApplicationSectionId,
    String? search,
    bool onlyTrashed = false,
  }) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'page': page,
        'per_page': perPage,
        'sort': 'display_order',
        if (jobApplicationSectionId != null)
          'filter[job_application_section_id]': jobApplicationSectionId
              .toString(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (onlyTrashed) 'only_trashed': 'true',
      },
    );

    if (result['status'] == true && result['data'] is Iterable) {
      final data = (result['data'] as Iterable)
          .map(
            (e) => JobApplicationSectionItemModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();

      return ApiReturnValueModel(
        status: true,
        data: data,
        recordsTotal: Utils.toIntSafe(result['recordsTotal']) ?? data.length,
        recordsFiltered:
            Utils.toIntSafe(result['recordsFiltered']) ?? data.length,
        meta: result['meta'] is Map<String, dynamic>
            ? ApiReturnValuePaginateModel.fromJson(result['meta'])
            : null,
      );
    }

    return ApiReturnValueModel(
      message: result['message'] ?? 'Internal server error',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationSectionItemModel>> create(
    JobApplicationSectionItemModel payload,
  ) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'create',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationSectionItemModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Section item created.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to create section item.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationSectionItemModel>> update(
    int id,
    JobApplicationSectionItemModel payload,
  ) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'update',
        'session': await Session.getSession(),
        'data': payload.toPayload(),
      }),
    );

    if (result['status'] == true) {
      final item = result['data'] is Map
          ? JobApplicationSectionItemModel.fromJson(
              Map<String, dynamic>.from(result['data']),
            )
          : null;
      return ApiReturnValueModel(
        status: true,
        data: item,
        message: result['message'] ?? 'Section item updated.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to update section item.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'delete',
        'session': await Session.getSession(),
      }),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Section item moved to trash.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to delete section item.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> restore(int id) async {
    final result = await ApiService().exec(
      '$action/$id/restore',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Section item restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(result, fallback: 'Failed to restore section item.'),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> forceDelete(int id) async {
    final result = await ApiService().exec(
      '$action/$id/force-delete',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Section item permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message:
          ApiService()._extractErrorMessage(result, fallback: 'Failed to permanently delete section item.'),
      exception: result['exception'] ?? {'status': false},
    );
  }
}
