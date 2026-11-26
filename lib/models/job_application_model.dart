part of 'model.dart';

// "job_application": {
//   "id": 81,
//   "job_identity": "33ET",
//   "cv_url": "https://drive.google.com/file/d/12KIfOKexACdN8TzS1tT5O6S_qvd6aKtk/view?usp=drivesdk",
//   "company_id": 89,
//   "position": "Programmer/IT",
//   "job_type": "Contract",
//   "location": "Kuningan District, West Java",
//   "source": "Jobstreet",
//   "apply_in": "Jobstreet",
//   "applied_at": "2026-11-09T09:02:00.000Z",
//   "salary": 7000000,
//   "notes": "Berdasarkan informasi lowongan, posisi ini berfokus pada pengelolaan sistem Smart Factory di lokasi perusahaan; menganalisis permasalahan teknis yang terjadi di lapangan; mengembangkan program sederhana untuk mendukung kebutuhan operasional; melaporkan permasalahan kompleks atau kritis kepada kantor pusat di Korea Selatan; mengoordinasikan sumber daya developer; serta menyesuaikan jadwal pengembangan sistem dengan kebutuhan bisnis;",
//   "created_at": "2026-11-09T09:13:03.020Z",
//   "updated_at": "2026-11-09T09:13:11.323Z",
//   "company": {}
//   "job_application_sections": [],
//   "job_application_activities": [],
// },

class JobApplicationModel extends Equatable {
  final int? id;
  final String? jobIdentity;
  final String? cvUrl;
  final int? companyId;
  final String? position;
  final String? jobType;
  final String? location;
  final String? source;
  final String? applyIn;
  final String? appliedAt;
  final int? salary;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;
  final CompanyModel? company;
  final List<JobApplicationSectionModel>? jobApplicationSections;
  final List<JobApplicationActivityModel>? jobApplicationActivities;

  const JobApplicationModel({
    this.id,
    this.jobIdentity,
    this.cvUrl,
    this.companyId,
    this.position,
    this.jobType,
    this.location,
    this.source,
    this.applyIn,
    this.appliedAt,
    this.salary,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.company,
    this.jobApplicationSections,
    this.jobApplicationActivities,
  });

  factory JobApplicationModel.fromJson(Map<String, dynamic> data) =>
      JobApplicationModel(
        id: Utils.toIntSafe(data['id']),
        jobIdentity: Utils.toStringSafe(data['job_identity']),
        cvUrl: Utils.toStringSafe(data['cv_url']),
        companyId: Utils.toIntSafe(data['company_id']),
        position: Utils.toStringSafe(data['position']),
        jobType: Utils.toStringSafe(data['job_type']),
        location: Utils.toStringSafe(data['location']),
        source: Utils.toStringSafe(data['source']),
        applyIn: Utils.toStringSafe(data['apply_in']),
        appliedAt: Utils.toStringSafe(data['applied_at']),
        salary: Utils.toIntSafe(data['salary']),
        notes: Utils.toStringSafe(data['notes']),
        createdAt: Utils.toStringSafe(data['created_at']),
        updatedAt: Utils.toStringSafe(data['updated_at']),
        company: (data['company'] != null)
            ? CompanyModel.fromJson(data['company'])
            : null,
        jobApplicationSections: (data['job_application_sections'] != null)
            ? List<JobApplicationSectionModel>.from(
                data['job_application_sections'].map(
                  (e) => JobApplicationSectionModel.fromJson(e),
                ),
              ).toList()
            : null,
        jobApplicationActivities: (data['job_application_activities'] != null)
            ? List<JobApplicationActivityModel>.from(
                data['job_application_activities'].map(
                  (e) => JobApplicationActivityModel.fromJson(e),
                ),
              ).toList()
            : null,
      );

  JobApplicationModel copyWith({
    int? id,
    String? jobIdentity,
    String? cvUrl,
    int? companyId,
    String? position,
    String? jobType,
    String? location,
    String? source,
    String? applyIn,
    String? appliedAt,
    int? salary,
    String? notes,
    String? createdAt,
    String? updatedAt,
    CompanyModel? company,
    List<JobApplicationSectionModel>? jobApplicationSections,
    List<JobApplicationActivityModel>? jobApplicationActivities,
  }) {
    return JobApplicationModel(
      id: id ?? this.id,
      jobIdentity: jobIdentity ?? this.jobIdentity,
      cvUrl: cvUrl ?? this.cvUrl,
      companyId: companyId ?? this.companyId,
      position: position ?? this.position,
      jobType: jobType ?? this.jobType,
      location: location ?? this.location,
      source: source ?? this.source,
      applyIn: applyIn ?? this.applyIn,
      appliedAt: appliedAt ?? this.appliedAt,
      salary: salary ?? this.salary,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      company: company ?? this.company,
      jobApplicationSections:
          jobApplicationSections ?? this.jobApplicationSections,
      jobApplicationActivities:
          jobApplicationActivities ?? this.jobApplicationActivities,
    );
  }

  @override
  List<Object?> get props => [
    id,
    jobIdentity,
    cvUrl,
    companyId,
    position,
    jobType,
    location,
    source,
    applyIn,
    appliedAt,
    salary,
    notes,
    createdAt,
    updatedAt,
    company,
    jobApplicationSections,
    jobApplicationActivities,
  ];
}
