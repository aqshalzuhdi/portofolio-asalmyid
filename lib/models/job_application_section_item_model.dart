part of 'model.dart';

class JobApplicationSectionItemModel extends Equatable {
  final int? id;
  final int? jobApplicationSectionId;
  final String? itemType;
  final String? content;
  final int? displayOrder;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  const JobApplicationSectionItemModel({
    this.id,
    this.jobApplicationSectionId,
    this.itemType,
    this.content,
    this.displayOrder,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  bool get isTrashed => deletedAt != null && deletedAt!.trim().isNotEmpty;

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
        deletedAt: Utils.toStringSafe(data['deleted_at']),
      );

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'job_application_section_id': jobApplicationSectionId,
      'item_type': (itemType ?? 'PARAGRAPH').trim().toUpperCase(),
      'content': (content ?? '').trim(),
      'display_order': displayOrder ?? 1,
    };
  }

  JobApplicationSectionItemModel copyWith({
    int? id,
    int? jobApplicationSectionId,
    String? itemType,
    String? content,
    int? displayOrder,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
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
      deletedAt: deletedAt ?? this.deletedAt,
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
    deletedAt,
  ];
}