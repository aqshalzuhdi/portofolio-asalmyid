part of 'service.dart';

class NotificationDeviceService {
  final String action = '/notification-device';

  Future<ApiReturnValueModel<NotificationDeviceModel>> sync({
    required String deviceId,
    required String platform,
    required String token,
    String provider = 'fcm',
    String? deviceName,
    String? appVersion,
    Map<String, dynamic>? providerMetadata,
  }) async {
    final session = await Session.getSession();
    if (session == null || session.isEmpty) {
      return const ApiReturnValueModel(
        status: false,
        message: 'No active session.',
      );
    }

    final payload = <String, dynamic>{
      'session': session,
      'device_id': deviceId,
      'provider': provider,
      'platform': platform,
      'token': token,
      if (deviceName != null && deviceName.isNotEmpty)
        'device_name': deviceName,
      if (appVersion != null && appVersion.isNotEmpty)
        'app_version': appVersion,
      if (providerMetadata != null) 'provider_metadata': providerMetadata,
    };

    final result = await ApiService().exec(
      '$action/sync',
      HttpMethod.POST,
      queryParameter: {'session': session},
      customHeaders: {'X-Session-Key': session},
      param: jsonEncode(payload),
    );

    if (result['status'] == true) {
      final model = (result['data'] is Map<String, dynamic>)
          ? NotificationDeviceModel.fromJson(result['data'])
          : null;
      return ApiReturnValueModel(status: true, data: model);
    }

    return ApiReturnValueModel(
      status: false,
      message: result['message']?.toString() ?? 'Failed to sync device token.',
      exception: result['exception'],
    );
  }

  Future<ApiReturnValueModel<bool>> revoke({
    required String deviceId,
    String provider = 'fcm',
  }) async {
    final session = await Session.getSession();
    if (session == null || session.isEmpty) {
      return const ApiReturnValueModel(status: true, data: true);
    }

    final result = await ApiService().exec(
      '$action/revoke',
      HttpMethod.POST,
      queryParameter: {'session': session},
      customHeaders: {'X-Session-Key': session},
      param: jsonEncode({
        'session': session,
        'device_id': deviceId,
        'provider': provider,
      }),
    );

    return ApiReturnValueModel(
      status: result['status'] == true,
      data: result['status'] == true,
      message: result['message']?.toString(),
    );
  }
}