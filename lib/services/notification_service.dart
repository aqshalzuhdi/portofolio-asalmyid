part of 'service.dart';

class NotificationListResponse {
  final List<NotificationModel> items;
  final int unreadCount;

  const NotificationListResponse({
    required this.items,
    required this.unreadCount,
  });
}

class NotificationService {
  final String action = '/notification';

  Future _authHeaders() async {
    final session = await Session.getSession();
    return {'X-Session-Key': session ?? ''};
  }

  Future<ApiReturnValueModel<NotificationListResponse>> list({
    String page = '1',
    String perPage = '15',
    String? isRead,
    String? deliveryStatus,
  }) async {
    final session = await Session.getSession();
    final query = <String, dynamic>{
      'session': session,
      'page': page,
      'per_page': perPage,
      if (isRead != null && isRead.isNotEmpty) 'is_read': isRead,
      if (deliveryStatus != null && deliveryStatus.isNotEmpty)
        'delivery_status': deliveryStatus,
    };

    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: query,
      customHeaders: await _authHeaders(),
    );

    if (result['status'] == true) {
      final rawList = (result['data'] is Iterable)
          ? (result['data'] as Iterable)
          : const <dynamic>[];
      final items = rawList
          .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final unreadCount = Utils.toIntSafe(result['unread_count']) ?? 0;

      return ApiReturnValueModel(
        status: true,
        data: NotificationListResponse(items: items, unreadCount: unreadCount),
        meta: (result['meta'] is Map<String, dynamic>)
            ? ApiReturnValuePaginateModel.fromJson(result['meta'])
            : null,
      );
    }

    return ApiReturnValueModel(
      message: result['message']?.toString() ?? 'Failed to load notifications.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<int>> unreadCount() async {
    final session = await Session.getSession();
    final result = await ApiService().exec(
      '$action/unread-count',
      HttpMethod.GET,
      queryParameter: {'session': session},
      customHeaders: await _authHeaders(),
    );

    if (result['status'] == true && result['data'] is Map) {
      final count = Utils.toIntSafe(result['data']['unread_count']) ?? 0;
      return ApiReturnValueModel(status: true, data: count);
    }

    return ApiReturnValueModel(
      message: result['message']?.toString() ?? 'Failed to fetch unread count.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<NotificationModel>> markAsRead(int id) async {
    final session = await Session.getSession();
    final result = await ApiService().exec(
      '$action/$id/read',
      HttpMethod.POST,
      queryParameter: {'session': session},
      customHeaders: await _authHeaders(),
      param: jsonEncode({'session': session}),
    );

    if (result['status'] == true) {
      final model = (result['data'] is Map<String, dynamic>)
          ? NotificationModel.fromJson(result['data'])
          : null;
      return ApiReturnValueModel(
        status: true,
        data: model,
        message: result['message']?.toString(),
      );
    }

    return ApiReturnValueModel(
      message: result['message']?.toString() ?? 'Failed to mark as read.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> markAllAsRead() async {
    final session = await Session.getSession();
    final result = await ApiService().exec(
      '$action/read-all',
      HttpMethod.POST,
      queryParameter: {'session': session},
      customHeaders: await _authHeaders(),
      param: jsonEncode({'session': session}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message']?.toString(),
      );
    }

    return ApiReturnValueModel(
      message: result['message']?.toString() ?? 'Failed to mark all as read.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<NotificationModel>> retry(int id) async {
    final session = await Session.getSession();
    final result = await ApiService().exec(
      '$action/$id/retry',
      HttpMethod.POST,
      queryParameter: {'session': session},
      customHeaders: await _authHeaders(),
      param: jsonEncode({'session': session}),
    );

    if (result['status'] == true) {
      final model = (result['data'] is Map<String, dynamic>)
          ? NotificationModel.fromJson(result['data'])
          : null;
      return ApiReturnValueModel(
        status: true,
        data: model,
        message: result['message']?.toString() ?? 'Notification re-queued.',
      );
    }

    return ApiReturnValueModel(
      message:
          result['message']?.toString() ?? 'Failed to retry notification.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final session = await Session.getSession();
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.DELETE,
      queryParameter: {'session': session},
      customHeaders: await _authHeaders(),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message']?.toString(),
      );
    }

    return ApiReturnValueModel(
      message:
          result['message']?.toString() ?? 'Failed to delete notification.',
      exception: result['exception'] ?? {'status': false},
    );
  }
}