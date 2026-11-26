part of 'model.dart';

// "job_application_sections": [
//   {
//     "id": 49,
//     "job_application_id": 130,
//     "section_type": "HEADING",
//     "title": "Job Description",
//     "display_order": 1,
//     "visibility": 1,
//     "created_at": "2026-11-20T06:04:51.500Z",
//     "updated_at": "2026-11-20T06:04:51.500Z",
//     "job_application_section_items": []
//   },
// ]

class JobApplicationSectionModel extends Equatable {
  final int? id;
  final int? jobApplicationId;
  final String? sectionType;
  final String? title;
  final int? displayOrder;
  final int? visibility;
  final String? createdAt;
  final String? updatedAt;
  final List<JobApplicationSectionItemModel>? jobApplicationSectionItems;

  const JobApplicationSectionModel({
    this.id,
    this.jobApplicationId,
    this.sectionType,
    this.title,
    this.displayOrder,
    this.visibility,
    this.createdAt,
    this.updatedAt,
    this.jobApplicationSectionItems,
  });

  factory JobApplicationSectionModel.fromJson(Map<String, dynamic> data) =>
      JobApplicationSectionModel(
        id: Utils.toIntSafe(data['id']),
        jobApplicationId: Utils.toIntSafe(data['job_application_id']),
        sectionType: Utils.toStringSafe(data['section_type']),
        title: Utils.toStringSafe(data['title']),
        displayOrder: Utils.toIntSafe(data['display_order']),
        visibility: Utils.toIntSafe(data['visibility']),
        createdAt: Utils.toStringSafe(data['created_at']),
        updatedAt: Utils.toStringSafe(data['updated_at']),
        jobApplicationSectionItems:
            (data['job_application_section_items'] != null)
            ? List<JobApplicationSectionItemModel>.from(
                data['job_application_section_items'].map(
                  (e) => JobApplicationSectionItemModel.fromJson(e),
                ),
              ).toList()
            : null,
      );

  JobApplicationSectionModel copyWith({
    int? id,
    int? jobApplicationId,
    String? sectionType,
    String? title,
    int? displayOrder,
    int? visibility,
    String? createdAt,
    String? updatedAt,
    List<JobApplicationSectionItemModel>? jobApplicationSectionItems,
  }) {
    return JobApplicationSectionModel(
      id: id ?? this.id,
      jobApplicationId: jobApplicationId ?? this.jobApplicationId,
      sectionType: sectionType ?? this.sectionType,
      title: title ?? this.title,
      displayOrder: displayOrder ?? this.displayOrder,
      visibility: visibility ?? this.visibility,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      jobApplicationSectionItems:
          jobApplicationSectionItems ?? this.jobApplicationSectionItems,
    );
  }

  @override
  List<Object?> get props => [
    id,
    jobApplicationId,
    sectionType,
    title,
    displayOrder,
    visibility,
    createdAt,
    updatedAt,
    jobApplicationSectionItems,
  ];
}
