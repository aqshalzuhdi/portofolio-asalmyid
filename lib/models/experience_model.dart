part of 'model.dart';

class ExperienceModel extends Equatable {
  final int? id;
  final int? companyId;
  final CompanyModel? company;
  final String? position;
  final String? employmentType;
  final String? location;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;
  final String? description;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  const ExperienceModel({
    this.id,
    this.companyId,
    this.company,
    this.position,
    this.employmentType,
    this.location,
    this.startDate,
    this.endDate,
    this.isCurrent = false,
    this.description,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  factory ExperienceModel.fromJson(Map<String, dynamic> data) {
    final rawCurrent = data['is_current'];
    final bool parsedCurrent = rawCurrent == true ||
        rawCurrent == 1 ||
        rawCurrent?.toString().trim() == '1' ||
        rawCurrent?.toString().trim().toLowerCase() == 'true';

    final rawActive = data['is_active'];
    final bool parsedActive = rawActive == null
        ? true
        : (rawActive == true ||
            rawActive == 1 ||
            rawActive.toString().trim() == '1' ||
            rawActive.toString().trim().toLowerCase() == 'true');

    CompanyModel? parsedCompany;
    if (data['company'] is Map) {
      parsedCompany = CompanyModel.fromJson(
        Map<String, dynamic>.from(data['company']),
      );
    }

    return ExperienceModel(
      id: Utils.toIntSafe(data['id']),
      companyId: Utils.toIntSafe(data['company_id']),
      company: parsedCompany,
      position:
          Utils.toStringSafe(data['position']) ??
          Utils.toStringSafe(data['title']),
      employmentType:
          Utils.toStringSafe(data['employment_type']) ??
          Utils.toStringSafe(data['type']),
      location: Utils.toStringSafe(data['location']),
      startDate: Utils.toStringSafe(data['start_date']),
      endDate: Utils.toStringSafe(data['end_date']),
      isCurrent: parsedCurrent,
      description: Utils.toStringSafe(data['description']),
      isActive: parsedActive,
      createdAt: Utils.toStringSafe(data['created_at']),
      updatedAt: Utils.toStringSafe(data['updated_at']),
      deletedAt: Utils.toStringSafe(data['deleted_at']),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'company_id': companyId,
      'position': position ?? '',
      'employment_type': employmentType ?? '',
      'location': location ?? '',
      'start_date': startDate ?? '',
      'end_date': isCurrent ? '' : (endDate ?? ''),
      'is_current': isCurrent ? 1 : 0,
      'description': description ?? '',
      'is_active': isActive ? 1 : 0,
    };
  }

  ExperienceModel copyWith({
    int? id,
    int? companyId,
    bool clearCompanyId = false,
    CompanyModel? company,
    bool clearCompany = false,
    String? position,
    String? employmentType,
    String? location,
    String? startDate,
    String? endDate,
    bool? isCurrent,
    String? description,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    String? deletedAt,
  }) {
    return ExperienceModel(
      id: id ?? this.id,
      companyId: clearCompanyId ? null : (companyId ?? this.companyId),
      company: clearCompany ? null : (company ?? this.company),
      position: position ?? this.position,
      employmentType: employmentType ?? this.employmentType,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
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
    companyId,
    company,
    position,
    employmentType,
    location,
    startDate,
    endDate,
    isCurrent,
    description,
    isActive,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}