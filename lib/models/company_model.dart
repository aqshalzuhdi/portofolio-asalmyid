part of 'model.dart';

// "company": {
//   "id": 89,
//   "name": "PT. FASHION STITCH JOSHUA",
//   "email": "",
//   "phone": "",
//   "website": "",
//   "industry": "Tekstil, Garment & Apparel Manufacturing",
//   "logo": "https://dohotalam.com/public/uploads/clients_partners-107.jpeg",
//   "address": "Dusun Manis, Desa Cieurih, Kecamatan Cidahu, Kabupaten Kuningan, Jawa Barat 45595",
//   "description": "",
//   "created_at": "2026-11-09T09:11:42.819Z",
//   "updated_at": "2026-11-09T09:11:42.819Z"
// }

class CompanyModel extends Equatable {
  final int? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? website;
  final String? industry;
  final String? logo;
  final String? address;
  final String? description;
  final String? createdAt;
  final String? updatedAt;

  const CompanyModel({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.website,
    this.industry,
    this.logo,
    this.address,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> data) => CompanyModel(
    id: Utils.toIntSafe(data['id']),
    name: Utils.toStringSafe(data['name']),
    email: Utils.toStringSafe(data['email']),
    phone: Utils.toStringSafe(data['phone']),
    website: Utils.toStringSafe(data['website']),
    industry: Utils.toStringSafe(data['industry']),
    logo: Utils.toStringSafe(data['logo']),
    address: Utils.toStringSafe(data['address']),
    description: Utils.toStringSafe(data['description']),
    createdAt: Utils.toStringSafe(data['created_at']),
    updatedAt: Utils.toStringSafe(data['updated_at']),
  );

  Map<String, dynamic> toPayload() {
    return {
      'name': name ?? '',
      'email': email ?? '',
      'phone': phone ?? '',
      'website': website ?? '',
      'industry': industry ?? '',
      'logo': logo ?? '',
      'address': address ?? '',
      'description': description ?? '',
    };
  }

  CompanyModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? website,
    String? industry,
    String? logo,
    String? address,
    String? description,
    String? createdAt,
    String? updatedAt,
  }) {
    return CompanyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      industry: industry ?? this.industry,
      logo: logo ?? this.logo,
      address: address ?? this.address,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    website,
    industry,
    logo,
    address,
    description,
    createdAt,
    updatedAt,
  ];
}
