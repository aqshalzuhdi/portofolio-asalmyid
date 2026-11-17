part of 'service.dart';

class DashboardService {
  String action = '/dashboard';

  Future<ApiReturnValueModel<DashboardOverviewModel>> overview() async {
    var result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    if (result['status']) {
      DashboardOverviewModel data = DashboardOverviewModel.fromJson(
        result['data'],
      );
      return ApiReturnValueModel(data: data);
    } else {
      return ApiReturnValueModel(
        message: result['message'] ?? 'Internal server error',
        exception: result['exception'] ?? {'status': false},
      );
    }
  }

  Future<ApiReturnValueModel<List<DashboardLatestActivityModel>>>
  latestActivity() async {
    var result = await ApiService().exec(
      action + ('/latest-activity'),
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        'page': '1',
        'per_page': '5',
      },
    );

    if (result['status']) {
      List<DashboardLatestActivityModel> data = (result['data'] as Iterable)
          .map((e) => DashboardLatestActivityModel.fromJson(e))
          .toList();

      return ApiReturnValueModel(data: data);
    } else {
      return ApiReturnValueModel(
        message: result['message'] ?? 'Internal server error',
        exception: result['exception'] ?? {'status': false},
      );
    }
  }
}
