part of 'model.dart';

// {
//   "job_application_section_items": [
//     {
//       "id": 284,
//       "job_application_section_id": 49,
//       "item_type": "PARAGRAPH",
//       "content": "Bertanggung jawab atas sistem dan jaringan, pemeliharaan software dan hardware komputer yang digunakan oleh perusahaan.",
//       "display_order": 1,
//       "created_at": "2026-11-20T06:05:26.172Z",
//       "updated_at": "2026-11-20T06:05:26.172Z"
//     }
//   ]
// }

class JobApplicationSectionItemModel extends Equatable {
  final int? id;
  final int? jobApplicationSectionId;
  final String? itemType;
  final String? content;
  final int? displayOrder;
  final String? createdAt;
  final String? updatedAt;

  const JobApplicationSectionItemModel({
    this.id,
    this.jobApplicationSectionId,
    this.itemType,
    this.content,
    this.displayOrder,
    this.createdAt,
    this.updatedAt,
  });

  factory JobApplicationSectionItemModel.fromJson(Map<String, dynamic> data) =>
      JobApplicationSectionItemModel(
        id: Utils.toIntSafe(data['id']),
        jobApplicationSectionId: Utils.toIntSafe(
          data['job_application_section_id'],
        ),
        itemType: Utils.toStringSafe(data['item_type']),
        content: Utils.toStringSafe(data['content']),
        displayOrder: Utils.toIntSafe(data['display_order']),
        createdAt: Utils.toStringSafe(data['created_at']),
        updatedAt: Utils.toStringSafe(data['updated_at']),
      );

  JobApplicationSectionItemModel copyWith({
    int? id,
    int? jobApplicationSectionId,
    String? itemType,
    String? content,
    int? displayOrder,
    String? createdAt,
    String? updatedAt,
  }) {
    return JobApplicationSectionItemModel(
      id: id ?? this.id,
      jobApplicationSectionId:
          jobApplicationSectionId ?? this.jobApplicationSectionId,
      itemType: itemType ?? this.itemType,
      content: content ?? this.content,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    jobApplicationSectionId,
    itemType,
    content,
    displayOrder,
    createdAt,
    updatedAt,
  ];
}
