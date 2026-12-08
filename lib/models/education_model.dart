part of 'model.dart';

class EducationModel extends Equatable {
  final int? id;
  final String? institution;
  final String? degree;
  final String? major;
  final String? location;
  final String? startDate;
  final String? endDate;
  final double? gpa;
  final String? description;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  const EducationModel({
    this.id,
    this.institution,
    this.degree,
    this.major,
    this.location,
    this.startDate,
    this.endDate,
    this.gpa,
    this.description,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory EducationModel.fromJson(Map<String, dynamic> data) {
    double? parsedGpa;
    if (data['gpa'] != null && data['gpa'].toString().trim().isNotEmpty) {
      parsedGpa = double.tryParse(data['gpa'].toString().trim());
    }

    final rawActive = data['is_active'];
    final bool parsedActive = rawActive == null
        ? true
        : (rawActive == true ||
            rawActive == 1 ||
            rawActive.toString().trim() == '1' ||
            rawActive.toString().trim().toLowerCase() == 'true');

    return EducationModel(
      id: Utils.toIntSafe(data['id']),
      institution: Utils.toStringSafe(data['institution']),
      degree: Utils.toStringSafe(data['degree']),
      major: Utils.toStringSafe(data['major']),
      location: Utils.toStringSafe(data['location']),
      startDate: Utils.toStringSafe(data['start_date']),
      endDate: Utils.toStringSafe(data['end_date']),
      gpa: parsedGpa,
      description: Utils.toStringSafe(data['description']),
      isActive: parsedActive,
      createdAt: Utils.toStringSafe(data['created_at']),
      updatedAt: Utils.toStringSafe(data['updated_at']),
      deletedAt: Utils.toStringSafe(data['deleted_at']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'institution': institution ?? '',
      'degree': degree ?? '',
      'major': major ?? '',
      'location': location ?? '',
      'start_date': startDate ?? '',
      'end_date': endDate ?? '',
      'gpa': gpa,
      'description': description ?? '',
      'is_active': isActive ? 1 : 0,
    };
  }

  EducationModel copyWith({
    int? id,
    String? institution,
    String? degree,
    String? major,
    String? location,
    String? startDate,
    String? endDate,
    double? gpa,
    String? description,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) {
    return EducationModel(
      id: id ?? this.id,
      institution: institution ?? this.institution,
      degree: degree ?? this.degree,
      major: major ?? this.major,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      gpa: gpa ?? this.gpa,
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
    institution,
    degree,
    major,
    location,
    startDate,
    endDate,
    gpa,
    description,
    isActive,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}