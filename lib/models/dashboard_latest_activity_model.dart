part of 'model.dart';

// {
//   "job_identity": "33ET",
//   "job_application": {},
//   "activity_date": "2026-11-11T07:49:00.000Z",
//   "status": 2,
//   "items": [
//       {
//          ....
//       }
//   ]
// }

class DashboardLatestActivityModel extends Equatable {
  final String? jobIdentity;
  final JobApplicationModel? jobApplication;
  final String? activityDate;
  final int? status;
  final List<JobApplicationActivityModel>? items;

  const DashboardLatestActivityModel({
    this.jobIdentity,
    this.jobApplication,
    this.activityDate,
    this.status,
    this.items,
  });

  factory DashboardLatestActivityModel.fromJson(Map<String, dynamic> data) =>
      DashboardLatestActivityModel(
        jobIdentity: Utils.toStringSafe(data['job_identity']),
        jobApplication: (data['job_application'] != null)
            ? JobApplicationModel.fromJson(data['job_application'])
            : null,
        activityDate: Utils.toStringSafe(data['activity_date']),
        status: Utils.toIntSafe(data['status']),
        items: (data['items'] != null)
            ? List<JobApplicationActivityModel>.from(
                data['items'].map(
                  (e) => JobApplicationActivityModel.fromJson(e),
                ),
              ).toList()
            : null,
      );

  DashboardLatestActivityModel copyWith({
    String? jobIdentity,
    JobApplicationModel? jobApplication,
    String? activityDate,
    int? status,
    List<JobApplicationActivityModel>? items,
  }) {
    return DashboardLatestActivityModel(
      jobIdentity: jobIdentity ?? this.jobIdentity,
      jobApplication: jobApplication ?? this.jobApplication,
      activityDate: activityDate ?? this.activityDate,
      status: status ?? this.status,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
    jobIdentity,
    jobApplication,
    activityDate,
    status,
    items,
  ];
}
