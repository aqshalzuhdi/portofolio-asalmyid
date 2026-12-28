part of 'model.dart';

class SessionModel extends Equatable {
  final int? id;
  final int? userId;
  final String deviceName;
  final bool isCurrent;
  final String accessExpiresAt;
  final String expiresAt;
  final String lastUsedAt;
  final String createdAt;

  const SessionModel({
    this.id,
    this.userId,
    required this.deviceName,
    required this.isCurrent,
    required this.accessExpiresAt,
    required this.expiresAt,
    required this.lastUsedAt,
    required this.createdAt,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: int.tryParse(json['id']?.toString() ?? ''),
      userId: int.tryParse(json['user_id']?.toString() ?? ''),
      deviceName: (json['device_name']?.toString().trim().isNotEmpty ?? false)
          ? json['device_name'].toString().trim()
          : 'Unknown device',
      isCurrent: json['is_current'] == true ||
          json['is_current']?.toString().toLowerCase() == 'true' ||
          json['is_current']?.toString() == '1',
      accessExpiresAt: json['access_expires_at']?.toString() ?? '',
      expiresAt: json['expires_at']?.toString() ?? '',
      lastUsedAt: json['last_used_at']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        deviceName,
        isCurrent,
        accessExpiresAt,
        expiresAt,
        lastUsedAt,
        createdAt,
      ];
}
