part of 'model.dart';

class JobApplicationActivityModel extends Equatable {
  final int? id;
  final int? jobApplicationId;
  final String? ipAddress;
  final String? activityType;
  final String? path;
  final String? userAgent;
  final String? notes;
  final String? activityDate;
  final int? status;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final JobApplicationActivityLocationModel? jobApplicationActivityLocation;

  const JobApplicationActivityModel({
    this.id,
    this.jobApplicationId,
    this.ipAddress,
    this.activityType,
    this.path,
    this.userAgent,
    this.notes,
    this.activityDate,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.jobApplicationActivityLocation,
  });

  bool get isTrashed => deletedAt != null && deletedAt!.trim().isNotEmpty;

  factory JobApplicationActivityModel.fromJson(Map<String, dynamic> data) =>
      JobApplicationActivityModel(
        id: Utils.toIntSafe(data['id']),
        jobApplicationId: Utils.toIntSafe(data['job_application_id']),
        ipAddress: Utils.toStringSafe(data['ip_address']),
        activityType: Utils.toStringSafe(data['activity_type']),
        path: Utils.toStringSafe(data['path']),
        userAgent: Utils.toStringSafe(data['user_agent']),
        notes: Utils.toStringSafe(data['notes']),
        activityDate: Utils.toStringSafe(data['activity_date']),
        status: Utils.toIntSafe(data['status']),
        createdAt: Utils.toStringSafe(data['created_at']),
        updatedAt: Utils.toStringSafe(data['updated_at']),
        deletedAt: Utils.toStringSafe(data['deleted_at']),
        jobApplicationActivityLocation:
            (data['job_application_activity_location'] is Map &&
                (data['job_application_activity_location'] as Map).isNotEmpty)
            ? JobApplicationActivityLocationModel.fromJson(
                Map<String, dynamic>.from(
                  data['job_application_activity_location'],
                ),
              )
            : null,
      );

  Map<String, dynamic> toJson() {
    final normalizedDate = Utils.normalizeApiDateTime(activityDate);
    final trimmedIp = (ipAddress ?? '').trim();
    final trimmedPath = (path ?? '').trim();
    final trimmedUa = (userAgent ?? '').trim();

    return <String, dynamic>{
      'job_application_id': jobApplicationId,
      'activity_type': (activityType ?? '').trim(),
      'status': status ?? 1,
      'activity_date': normalizedDate,
      'notes': (notes ?? '').trim(),
      if (trimmedIp.isNotEmpty) 'ip_address': trimmedIp,
      if (trimmedPath.isNotEmpty) 'path': trimmedPath,
      if (trimmedUa.isNotEmpty) 'user_agent': trimmedUa,
    };
  }

  JobApplicationActivityModel copyWith({
    int? id,
    int? jobApplicationId,
    String? ipAddress,
    String? activityType,
    String? path,
    String? userAgent,
    String? notes,
    String? activityDate,
    int? status,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
    JobApplicationActivityLocationModel? jobApplicationActivityLocation,
  }) {
    return JobApplicationActivityModel(
      id: id ?? this.id,
      jobApplicationId: jobApplicationId ?? this.jobApplicationId,
      ipAddress: ipAddress ?? this.ipAddress,
      activityType: activityType ?? this.activityType,
      path: path ?? this.path,
      userAgent: userAgent ?? this.userAgent,
      notes: notes ?? this.notes,
      activityDate: activityDate ?? this.activityDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      jobApplicationActivityLocation:
          jobApplicationActivityLocation ?? this.jobApplicationActivityLocation,
    );
  }

  @override
  List<Object?> get props => [
    id,
    jobApplicationId,
    ipAddress,
    activityType,
    path,
    userAgent,
    notes,
    activityDate,
    status,
    createdAt,
    updatedAt,
    deletedAt,
    jobApplicationActivityLocation,
  ];
}