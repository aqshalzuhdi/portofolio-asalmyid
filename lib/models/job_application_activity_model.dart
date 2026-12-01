part of 'model.dart';

// {
//   "id": 159,
//   "job_application_id": 81,
//   "ip_address": "",
//   "activity_type": "JOB_UPDATED",
//   "path": "",
//   "user_agent": "",
//   "notes": "Email notification by jobstreet",
//   "activity_date": "2026-11-11T07:49:00.000Z",
//   "status": 2,
//   "created_at": "2026-11-11T08:21:47.614Z",
//   "updated_at": "2026-11-11T08:21:47.614Z",
//   "job_application_activity_locations": [],
// }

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
    this.jobApplicationActivityLocation,
  });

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
        jobApplicationActivityLocation:
            (data['job_application_activity_locations'] != null &&
                data['job_application_activity_locations'].length != 0)
            ? JobApplicationActivityLocationModel.fromJson(
                data['job_application_activity_locations'][0],
              )
            : null,
      );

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
    jobApplicationActivityLocation,
  ];
}
