part of 'service.dart';

class JobApplicationTailoredCvService {
  final String action = '/job-application/tailored-cv';

  Future<ApiReturnValueModel<List<JobApplicationTailoredCvModel>>> list({
    required int jobApplicationId,
    String page = '1',
    String perPage = '50',
    String? search,
  }) async {
    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'job_application_id': jobApplicationId.toString(),
        'page': page,
        'per_page': perPage,
        'sort': '-id',
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );

    if (result['status'] == true && result['data'] is Iterable) {
      final data = (result['data'] as Iterable)
          .map(
            (e) => JobApplicationTailoredCvModel.fromJson(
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
      message: result['message'] ?? 'Failed to fetch Tailored CVs.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> find({
    required int id,
  }) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    if (result['status'] == true && result['data'] is Map) {
      final item = JobApplicationTailoredCvModel.fromJson(
        Map<String, dynamic>.from(result['data']),
      );
      return ApiReturnValueModel(status: true, data: item);
    }

    return ApiReturnValueModel(
      message: result['message'] ?? 'Tailored CV not found.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> generate({
    required int jobApplicationId,
    String? model,
  }) async {
    final trimmedModel = (model ?? '').trim();

    final result = await ApiService().exec(
      action,
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'create',
        'session': await Session.getSession(),
        'data': {
          'job_application_id': jobApplicationId,
          if (trimmedModel.isNotEmpty) 'model': trimmedModel,
        },
      }),
    );

    if (result['status'] == true) {
      JobApplicationTailoredCvModel? item;
      final rawData = result['data'];
      if (rawData is Map) {
        final dataMap = Map<String, dynamic>.from(rawData);
        if (dataMap['tailored_cv'] is Map) {
          item = JobApplicationTailoredCvModel.fromJson(
            Map<String, dynamic>.from(dataMap['tailored_cv']),
          );
        } else {
          item = JobApplicationTailoredCvModel.fromJson(dataMap);
        }
      }

      return ApiReturnValueModel(
        status: true,
        data: item,
        message:
            result['message'] ??
            'Tailored CV generation request queued successfully.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to queue Tailored CV generation.',
      ),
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
        message: result['message'] ?? 'Tailored CV deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to delete Tailored CV.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
  }
}
