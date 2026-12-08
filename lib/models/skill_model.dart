part of 'model.dart';

class SkillModel extends Equatable {
  final int? id;
  final String? category;
  final String? name;
  final String? image;
  final String? description;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  const SkillModel({
    this.id,
    this.category,
    this.name,
    this.image,
    this.description,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory SkillModel.fromJson(Map<String, dynamic> data) {
    final rawActive = data['is_active'];
    final bool parsedActive = rawActive == null
        ? true
        : (rawActive == true ||
            rawActive == 1 ||
            rawActive.toString().trim() == '1' ||
            rawActive.toString().trim().toLowerCase() == 'true');

    return SkillModel(
      id: Utils.toIntSafe(data['id']),
      category: Utils.toStringSafe(data['category']),
      name: Utils.toStringSafe(data['name']),
      image: Utils.toStringSafe(data['image']),
      description: Utils.toStringSafe(data['description']),
      isActive: parsedActive,
      createdAt: Utils.toStringSafe(data['created_at']),
      updatedAt: Utils.toStringSafe(data['updated_at']),
      deletedAt: Utils.toStringSafe(data['deleted_at']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'category': category ?? '',
      'name': name ?? '',
      'image': image ?? '',
      'description': description ?? '',
      'is_active': isActive ? 1 : 0,
    };
  }

  SkillModel copyWith({
    int? id,
    String? category,
    String? name,
    String? image,
    String? description,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) {
    return SkillModel(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name ?? this.name,
      image: image ?? this.image,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    category,
    name,
    image,
    description,
    isActive,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}