part of 'service.dart';

class AnalyticsService {
  String action = '/analytics';

  Future<ApiReturnValueModel<AnalyticsModel>> fetch() async {
    var result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    Utils.log(result);

    if (result['status'] == true) {
      if (result['data'] == null) {
        final notFound = ApiService.buildErrorResponse(
          type: 'HttpException',
          title: '404 Data Not Found',
          subTitle: 'No analytics data found',
          message: 'Analytics data is currently empty.',
          endpoint: action,
          statusCode: 404,
          osError: 'Empty dataset returned from $action',
        );

        return ApiReturnValueModel(
          message: notFound['message'],
          exception: notFound['exception'],
        );
      }

      AnalyticsModel data = AnalyticsModel.fromJson(result['data']);

      return ApiReturnValueModel(status: result['status'], data: data);
    } else {
      return ApiReturnValueModel(
        message: result['message'] ?? 'Internal server error',
        exception: result['exception'] ?? {'status': false},
      );
    }
  }
}