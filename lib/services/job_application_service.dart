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

    if (result['status'] && result['data'] != []) {
      List<JobApplicationModel> data = (result['data'] as Iterable)
          .map((e) => JobApplicationModel.fromJson(e))
          .toList();

      if (data.isEmpty) {
        final notFound = ApiService.buildErrorResponse(
          type: 'HttpException',
          title: '404 Data Not Found',
          subTitle: 'No job applications found',
          message: (search != null && search.isNotEmpty)
              ? 'No job applications matched "$search".'
              : 'Job application data is currently empty.',
          endpoint: action,
          statusCode: 404,
          osError: 'Empty dataset returned from $action',
        );

        return ApiReturnValueModel(
          message: notFound['message'],
          exception: notFound['exception'],
        );
      }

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
      action + ("/") + id,
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    Utils.log(result);

    if (result['status']) {
      JobApplicationModel data = JobApplicationModel.fromJson(result['data']);

      if (result['data'] == null) {
        final notFound = ApiService.buildErrorResponse(
          type: 'HttpException',
          title: '404 Data Not Found',
          subTitle: 'No job application detail found',
          message: 'Job application detail data is currently empty.',
          endpoint: action,
          statusCode: 404,
          osError: 'Empty dataset returned from $action',
        );

        return ApiReturnValueModel(
          message: notFound['message'],
          exception: notFound['exception'],
        );
      }

      return ApiReturnValueModel(status: result['status'], data: data);
    } else {
      return ApiReturnValueModel(
        message: result['message'] ?? 'Internal server error',
        exception: result['exception'] ?? {'status': false},
      );
    }
  }
}
