part of 'model.dart';

class JobApplicationSectionModel extends Equatable {
  final int? id;
  final int? jobApplicationId;
  final String? sectionType;
  final String? title;
  final int? displayOrder;
  final int? visibility;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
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
    this.deletedAt,
    this.jobApplicationSectionItems,
  });

  bool get isVisible => (visibility ?? 1) == 1;

  bool get isTrashed => deletedAt != null && deletedAt!.trim().isNotEmpty;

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
        deletedAt: Utils.toStringSafe(data['deleted_at']),
        jobApplicationSectionItems:
            (data['job_application_section_items'] is Iterable)
            ? List<JobApplicationSectionItemModel>.from(
                (data['job_application_section_items'] as Iterable).map(
                  (e) => JobApplicationSectionItemModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                ),
              )
            : null,
      );

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'job_application_id': jobApplicationId,
      'section_type': (sectionType ?? 'TEXT').trim().toUpperCase(),
      'title': (title ?? '').trim(),
      'visibility': visibility ?? 1,
      'display_order': displayOrder ?? 1,
    };
  }

  JobApplicationSectionModel copyWith({
    int? id,
    int? jobApplicationId,
    String? sectionType,
    String? title,
    int? displayOrder,
    int? visibility,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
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
      deletedAt: deletedAt ?? this.deletedAt,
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
    deletedAt,
    jobApplicationSectionItems,
  ];
}