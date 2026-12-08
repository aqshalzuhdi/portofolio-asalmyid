part of 'model.dart';

class NotificationDeviceModel extends Equatable {
  final int? id;
  final int? userId;
  final String? deviceId;
  final String? provider;
  final String? platform;
  final String? token;
  final String? deviceName;
  final String? appVersion;
  final bool isActive;
  final String? lastUsedAt;
  final String? createdAt;
  final String? updatedAt;

  const NotificationDeviceModel({
    this.id,
    this.userId,
    this.deviceId,
    this.provider,
    this.platform,
    this.token,
    this.deviceName,
    this.appVersion,
    this.isActive = true,
    this.lastUsedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory NotificationDeviceModel.fromJson(Map<String, dynamic> data) =>
      NotificationDeviceModel(
        id: Utils.toIntSafe(data['id']),
        userId: Utils.toIntSafe(data['user_id']),
        deviceId: Utils.toStringSafe(data['device_id']),
        provider: Utils.toStringSafe(data['provider']),
        platform: Utils.toStringSafe(data['platform']),
        token: Utils.toStringSafe(data['token']),
        deviceName: Utils.toStringSafe(data['device_name']),
        appVersion: Utils.toStringSafe(data['app_version']),
        isActive:
            data['is_active'] == true ||
            data['is_active'] == 1 ||
            data['is_active']?.toString().toLowerCase() == 'true',
        lastUsedAt: Utils.toStringSafe(data['last_used_at']),
        createdAt: Utils.toStringSafe(data['created_at']),
        updatedAt: Utils.toStringSafe(data['updated_at']),
      );

  @override
  List<Object?> get props => [
    id,
    userId,
    deviceId,
    provider,
    platform,
    token,
    deviceName,
    appVersion,
    isActive,
    lastUsedAt,
    createdAt,
    updatedAt,
  ];
}