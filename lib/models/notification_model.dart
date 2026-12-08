part of 'model.dart';

class NotificationModel extends Equatable {
  final int? id;
  final String? type;
  final String? title;
  final String? body;
  final Map<String, dynamic>? dataPayload;
  final bool isRead;
  final String? readAt;
  final String? deliveryStatus;
  final int retryCount;
  final String? lastError;
  final String? sentAt;
  final String? createdAt;
  final String? updatedAt;

  const NotificationModel({
    this.id,
    this.type,
    this.title,
    this.body,
    this.dataPayload,
    this.isRead = false,
    this.readAt,
    this.deliveryStatus,
    this.retryCount = 0,
    this.lastError,
    this.sentAt,
    this.createdAt,
    this.updatedAt,
  });

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      return lower == 'true' || lower == '1' || lower == 'yes';
    }
    return false;
  }

  static Map<String, dynamic>? _parsePayload(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return null;
  }

  factory NotificationModel.fromJson(Map<String, dynamic> data) =>
      NotificationModel(
        id: Utils.toIntSafe(data['id']),
        type: Utils.toStringSafe(data['type']),
        title: Utils.toStringSafe(data['title']),
        body: Utils.toStringSafe(data['body']),
        dataPayload: _parsePayload(data['data_payload']),
        isRead: _parseBool(data['is_read']),
        readAt: Utils.toStringSafe(data['read_at']),
        deliveryStatus: Utils.toStringSafe(data['delivery_status']),
        retryCount: Utils.toIntSafe(data['retry_count']) ?? 0,
        lastError: Utils.toStringSafe(data['last_error']),
        sentAt: Utils.toStringSafe(data['sent_at']),
        createdAt: Utils.toStringSafe(data['created_at']),
        updatedAt: Utils.toStringSafe(data['updated_at']),
      );

  int? get jobApplicationId =>
      Utils.toIntSafe(dataPayload?['job_application_id']);
  String? get jobIdentity => Utils.toStringSafe(dataPayload?['job_identity']);
  int? get activityId => Utils.toIntSafe(dataPayload?['activity_id']);
  String? get ipAddress => Utils.toStringSafe(dataPayload?['ip_address']);
  String? get path => Utils.toStringSafe(dataPayload?['path']);

  bool get canRetry =>
      (deliveryStatus ?? '').toLowerCase() == 'failed' ||
      (deliveryStatus ?? '').toLowerCase() == 'pending';

  NotificationModel copyWith({
    int? id,
    String? type,
    String? title,
    String? body,
    Map<String, dynamic>? dataPayload,
    bool? isRead,
    String? readAt,
    String? deliveryStatus,
    int? retryCount,
    String? lastError,
    String? sentAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      dataPayload: dataPayload ?? this.dataPayload,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      sentAt: sentAt ?? this.sentAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    dataPayload,
    isRead,
    readAt,
    deliveryStatus,
    retryCount,
    lastError,
    sentAt,
    createdAt,
    updatedAt,
  ];
}