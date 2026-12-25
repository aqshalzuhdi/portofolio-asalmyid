part of 'model.dart';

class JobApplicationModel extends Equatable {
  final int? id;
  final String? jobIdentity;
  final String? cvUrl;
  final String? cvOriginFilename;
  final String? cvAiFilename;
  final String? cvAiUrl;
  final String? coverLetterAiFilename;
  final String? coverLetterAiUrl;
  final String? externalJobHash;
  final String? sourcePortalKey;
  final String? sourceApplyUrl;
  final String? gateStatus;
  final String? gateScore;
  final String? discoveredAt;
  final int? companyId;
  final String? position;
  final String? jobType;
  final String? location;
  final String? source;
  final String? applyIn;
  final String? appliedAt;
  final int? status;
  final int? salary;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final CompanyModel? company;
  final List<JobApplicationSectionModel>? jobApplicationSections;
  final List<JobApplicationActivityModel>? jobApplicationActivities;

  const JobApplicationModel({
    this.id,
    this.jobIdentity,
    this.cvUrl,
    this.cvOriginFilename,
    this.cvAiFilename,
    this.cvAiUrl,
    this.coverLetterAiFilename,
    this.coverLetterAiUrl,
    this.externalJobHash,
    this.sourcePortalKey,
    this.sourceApplyUrl,
    this.gateStatus,
    this.gateScore,
    this.discoveredAt,
    this.companyId,
    this.position,
    this.jobType,
    this.location,
    this.source,
    this.applyIn,
    this.appliedAt,
    this.status,
    this.salary,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.company,
    this.jobApplicationSections,
    this.jobApplicationActivities,
  });

  bool get isTrashed => deletedAt != null && deletedAt!.trim().isNotEmpty;

  bool get hasOriginCv =>
      (cvUrl ?? '').trim().isNotEmpty ||
      (cvOriginFilename ?? '').trim().isNotEmpty;

  bool get hasAiCv =>
      (cvAiUrl ?? '').trim().isNotEmpty ||
      (cvAiFilename ?? '').trim().isNotEmpty;

  bool get hasCoverLetterAi =>
      (coverLetterAiUrl ?? '').trim().isNotEmpty ||
      (coverLetterAiFilename ?? '').trim().isNotEmpty;

  String get normalizedGateStatus {
    final s = latestStatus;
    if (s == 16) return 'JOB_DISCOVERED';
    if (s == 17) return 'SKIPPED_PRE_APPLY';
    if (s == 2) return 'UNDER_REVIEW';
    if (s == 1) return 'APPLIED';
    if (s == 10) return 'WITHDRAWN';
    if (s == 0) return 'REJECTED';
    return '';
  }

  bool get isPendingReview => latestStatus == 16;

  bool get isGateApplied => latestStatus == 1;

  bool get isGateSkipped => latestStatus == 17 || latestStatus == 10 || latestStatus == 0;

  bool get hasSafeApplyUrl {
    final raw = (sourceApplyUrl ?? '').trim();
    if (raw.isEmpty) return false;
    final uri = Uri.tryParse(raw);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  int get latestStatus {
    if (jobApplicationActivities != null &&
        jobApplicationActivities!.isNotEmpty) {
      return jobApplicationActivities!.first.status ?? status ?? 1;
    }
    return status ?? 1;
  }

  String? get latestActivityDate {
    if (jobApplicationActivities != null &&
        jobApplicationActivities!.isNotEmpty) {
      return jobApplicationActivities!.first.activityDate;
    }
    return appliedAt;
  }

  factory JobApplicationModel.fromJson(Map<String, dynamic> data) =>
      JobApplicationModel(
        id: Utils.toIntSafe(data['id']),
        jobIdentity: Utils.toStringSafe(data['job_identity']),
        cvUrl: Utils.toStringSafe(data['cv_url']),
        cvOriginFilename: Utils.toStringSafe(data['cv_origin_filename']),
        cvAiFilename: Utils.toStringSafe(data['cv_ai_filename']),
        cvAiUrl: Utils.toStringSafe(data['cv_ai_url']),
        coverLetterAiFilename: Utils.toStringSafe(
          data['cover_letter_ai_filename'],
        ),
        coverLetterAiUrl: Utils.toStringSafe(data['cover_letter_ai_url']),
        externalJobHash: Utils.toStringSafe(data['external_job_hash']),
        sourcePortalKey: Utils.toStringSafe(data['source_portal_key']),
        sourceApplyUrl: Utils.toStringSafe(data['source_apply_url']),
        gateStatus: Utils.toStringSafe(data['gate_status']),
        gateScore: Utils.toStringSafe(data['gate_score']),
        discoveredAt: Utils.toStringSafe(data['discovered_at']),
        companyId: Utils.toIntSafe(data['company_id']),
        position: Utils.toStringSafe(data['position']),
        jobType: Utils.toStringSafe(data['job_type']),
        location: Utils.toStringSafe(data['location']),
        source: Utils.toStringSafe(data['source']),
        applyIn: Utils.toStringSafe(data['apply_in']),
        appliedAt: Utils.toStringSafe(data['applied_at']),
        status: Utils.toIntSafe(data['status']),
        salary: Utils.toIntSafe(data['salary']),
        notes: Utils.toStringSafe(data['notes']),
        createdAt: Utils.toStringSafe(data['created_at']),
        updatedAt: Utils.toStringSafe(data['updated_at']),
        deletedAt: Utils.toStringSafe(data['deleted_at']),
        company: (data['company'] is Map<String, dynamic>)
            ? CompanyModel.fromJson(data['company'])
            : null,
        jobApplicationSections: (data['job_application_sections'] is Iterable)
            ? List<JobApplicationSectionModel>.from(
                (data['job_application_sections'] as Iterable).map(
                  (e) => JobApplicationSectionModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                ),
              )
            : null,
        jobApplicationActivities:
            (data['job_application_activities'] is Iterable)
            ? List<JobApplicationActivityModel>.from(
                (data['job_application_activities'] as Iterable).map(
                  (e) => JobApplicationActivityModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                ),
              )
            : null,
      );

  Map<String, dynamic> toPayload() {
    final trimmedIdentity = (jobIdentity ?? '').trim();
    final trimmedCvUrl = (cvUrl ?? '').trim();
    final normalizedAppliedAt = Utils.normalizeApiDateTime(appliedAt);

    return {
      if (trimmedIdentity.isNotEmpty) 'job_identity': trimmedIdentity,
      if (trimmedCvUrl.isNotEmpty) 'cv_url': trimmedCvUrl,
      'company_id': companyId,
      'position': (position ?? '').trim(),
      'job_type': (jobType ?? '').trim(),
      'location': (location ?? '').trim(),
      'source': (source ?? '').trim(),
      'apply_in': (applyIn ?? '').trim(),
      'applied_at': normalizedAppliedAt,
      if (status != null) 'status': status,
      'salary': salary ?? 0,
      'notes': (notes ?? '').trim(),
    };
  }

  JobApplicationModel copyWith({
    int? id,
    String? jobIdentity,
    String? cvUrl,
    String? cvOriginFilename,
    String? cvAiFilename,
    String? cvAiUrl,
    String? coverLetterAiFilename,
    String? coverLetterAiUrl,
    String? externalJobHash,
    String? sourcePortalKey,
    String? sourceApplyUrl,
    String? gateStatus,
    String? gateScore,
    String? discoveredAt,
    int? companyId,
    String? position,
    String? jobType,
    String? location,
    String? source,
    String? applyIn,
    String? appliedAt,
    int? status,
    int? salary,
    String? notes,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
    CompanyModel? company,
    List<JobApplicationSectionModel>? jobApplicationSections,
    List<JobApplicationActivityModel>? jobApplicationActivities,
  }) {
    return JobApplicationModel(
      id: id ?? this.id,
      jobIdentity: jobIdentity ?? this.jobIdentity,
      cvUrl: cvUrl ?? this.cvUrl,
      cvOriginFilename: cvOriginFilename ?? this.cvOriginFilename,
      cvAiFilename: cvAiFilename ?? this.cvAiFilename,
      cvAiUrl: cvAiUrl ?? this.cvAiUrl,
      coverLetterAiFilename:
          coverLetterAiFilename ?? this.coverLetterAiFilename,
      coverLetterAiUrl: coverLetterAiUrl ?? this.coverLetterAiUrl,
      externalJobHash: externalJobHash ?? this.externalJobHash,
      sourcePortalKey: sourcePortalKey ?? this.sourcePortalKey,
      sourceApplyUrl: sourceApplyUrl ?? this.sourceApplyUrl,
      gateStatus: gateStatus ?? this.gateStatus,
      gateScore: gateScore ?? this.gateScore,
      discoveredAt: discoveredAt ?? this.discoveredAt,
      companyId: companyId ?? this.companyId,
      position: position ?? this.position,
      jobType: jobType ?? this.jobType,
      location: location ?? this.location,
      source: source ?? this.source,
      applyIn: applyIn ?? this.applyIn,
      appliedAt: appliedAt ?? this.appliedAt,
      status: status ?? this.status,
      salary: salary ?? this.salary,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    cvOriginFilename,
    cvAiFilename,
    cvAiUrl,
    coverLetterAiFilename,
    coverLetterAiUrl,
    externalJobHash,
    sourcePortalKey,
    sourceApplyUrl,
    gateStatus,
    gateScore,
    discoveredAt,
    companyId,
    position,
    jobType,
    location,
    source,
    applyIn,
    appliedAt,
    status,
    salary,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
    company,
    jobApplicationSections,
    jobApplicationActivities,
  ];
}
