part of 'service.dart';

class JobApplicationService {
  String action = '/job-application';

  Future<ApiReturnValueModel<List<JobApplicationModel>>> list({
    String page = '1',
    String perPage = '6',
    String? search,
  }) async {
    var result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'page': page,
        'per_page': perPage,
        'search': search,
      },
    );

    if (result['status']) {
      List<JobApplicationModel> data = (result['data'] as Iterable)
          .map((e) => JobApplicationModel.fromJson(e))
          .toList();
      return ApiReturnValueModel(
        status: result['status'],
        data: data,
        recordsTotal: result['recordsTotal'] ?? 0,
        recordsFiltered: result['recordsFiltered'] ?? 0,
        meta: ApiReturnValuePaginateModel.fromJson(result['meta']),
      );
    } else {
      return ApiReturnValueModel(
        message: result['message'] ?? 'Internal server error',
        exception: result['exception'] ?? {'status': false},
      );
    }
  }

  Future<ApiReturnValueModel<JobApplicationModel>> find({
    String id = '',
  }) async {
    var result = await ApiService().exec(
      action + ("/find"),
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession(), 'id': id},
    );

    print(result);

    if (result['status']) {
      JobApplicationModel data = JobApplicationModel.fromJson(result['data']);

      return ApiReturnValueModel(status: result['status'], data: data);
    } else {
      return ApiReturnValueModel(
        message: result['message'] ?? 'Internal server error',
        exception: result['exception'] ?? {'status': false},
      );
    }
  }
}
