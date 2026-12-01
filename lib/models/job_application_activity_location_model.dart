part of 'model.dart';

// {
//   "id": 12,
//   "job_application_activity_id": 339,
//   "ip_address": "54.208.134.168",
//   "continent": "NA",
//   "country": "US",
//   "country_name": "United States",
//   "region_code": "VA",
//   "region": "Virginia",
//   "city": "Ashburn",
//   "district": "Loudoun",
//   "postal": 20149,
//   "latitude": 39.0438,
//   "longitude": -77.4874,
//   "timezone": "America/New_York",
//   "asn": 14618,
//   "as_name": "Amazon.com, Inc.",
//   "isp": "Amazon.com, Inc.",
//   "org": "Amazon Technologies Inc.",
//   "connection_type": "Corporate",
//   "user_type": "hosting",
//   "is_anycast": false,
//   "raw_payload": "{\n  \"ip\": \"54.208.134.168\",\n  \"city\": \"Ashburn\",\n  \"city_geoname_id\": 4744870,\n  \"region\": \"Virginia\",\n  \"region_code\": \"VA\",\n  \"region_geoname_id\": 6254928,\n  \"district\": \"Loudoun\",\n  \"district_code\": null,\n  \"district_geoname_id\": 4770746,\n  \"country\": \"US\",\n  \"country_name\": \"United States\",\n  \"country_geoname_id\": 6252001,\n  \"is_eu\": false,\n  \"continent\": \"NA\",\n  \"continent_name\": \"North America\",\n  \"continent_geoname_id\": 6255149,\n  \"loc\": \"39.0438,-77.4874\",\n  \"latitude\": 39.0438,\n  \"longitude\": -77.4874,\n  \"postal\": \"20149\",\n  \"timezone\": \"America/New_York\",\n  \"weather_code\": \"USVA0027\",\n  \"asn\": 14618,\n  \"as_name\": \"Amazon.com, Inc.\",\n  \"isp\": \"Amazon.com, Inc.\",\n  \"org\": \"Amazon Technologies Inc.\",\n  \"connection_type\": \"Corporate\",\n  \"user_type\": \"hosting\",\n  \"is_anycast\": false\n}\n",
//   "created_at": "2026-11-30T23:37:34.193Z",
//   "updated_at": "2026-11-30T23:37:34.193Z"
// }

class JobApplicationActivityLocationModel extends Equatable {
  final int? id;
  final int? jobApplicationActivityId;
  final String? ipAddress;
  final String? continent;
  final String? country;
  final String? countryName;
  final String? regionCode;
  final String? region;
  final String? city;
  final String? district;
  final int? postal;
  final double? latitude;
  final double? longitude;
  final String? timezone;
  final int? asn;
  final String? asName;
  final String? isp;
  final String? org;
  final String? connectionType;
  final String? userType;
  final bool? isAnycast;
  final String? rawPayload;
  final String? createdAt;
  final String? updatedAt;

  const JobApplicationActivityLocationModel({
    this.id,
    this.jobApplicationActivityId,
    this.ipAddress,
    this.continent,
    this.country,
    this.countryName,
    this.regionCode,
    this.region,
    this.city,
    this.district,
    this.postal,
    this.latitude,
    this.longitude,
    this.timezone,
    this.asn,
    this.asName,
    this.isp,
    this.org,
    this.connectionType,
    this.userType,
    this.isAnycast,
    this.rawPayload,
    this.createdAt,
    this.updatedAt,
  });

  factory JobApplicationActivityLocationModel.fromJson(
    Map<String, dynamic> data,
  ) => JobApplicationActivityLocationModel(
    id: Utils.toIntSafe(data['id']),
    jobApplicationActivityId: Utils.toIntSafe(
      data['job_application_activity_id'],
    ),
    ipAddress: Utils.toStringSafe(data['ip_address']),
    continent: Utils.toStringSafe(data['continent']),
    country: Utils.toStringSafe(data['country']),
    countryName: Utils.toStringSafe(data['country_name']),
    regionCode: Utils.toStringSafe(data['region_code']),
    region: Utils.toStringSafe(data['region']),
    city: Utils.toStringSafe(data['city']),
    district: Utils.toStringSafe(data['district']),
    postal: Utils.toIntSafe(data['postal']),
    latitude: Utils.toDoubleSafe(data['latitude']),
    longitude: Utils.toDoubleSafe(data['longitude']),
    timezone: Utils.toStringSafe(data['timezone']),
    asn: Utils.toIntSafe(data['asn']),
    asName: Utils.toStringSafe(data['as_name']),
    isp: Utils.toStringSafe(data['isp']),
    org: Utils.toStringSafe(data['org']),
    connectionType: Utils.toStringSafe(data['connection_type']),
    userType: Utils.toStringSafe(data['user_type']),
    isAnycast: data['is_anycast'],
    rawPayload: Utils.toStringSafe(data['raw_payload']),
    createdAt: Utils.toStringSafe(data['created_at']),
    updatedAt: Utils.toStringSafe(data['updated_at']),
  );

  JobApplicationActivityLocationModel copyWith({
    int? id,
    int? jobApplicationActivityId,
    String? ipAddress,
    String? continent,
    String? country,
    String? countryName,
    String? regionCode,
    String? region,
    String? city,
    String? district,
    int? postal,
    double? latitude,
    double? longitude,
    String? timezone,
    int? asn,
    String? asName,
    String? isp,
    String? org,
    String? connectionType,
    String? userType,
    bool? isAnycast,
    String? rawPayload,
    String? createdAt,
    String? updatedAt,
  }) {
    return JobApplicationActivityLocationModel(
      id: id ?? this.id,
      jobApplicationActivityId:
          jobApplicationActivityId ?? this.jobApplicationActivityId,
      ipAddress: ipAddress ?? this.ipAddress,
      continent: continent ?? this.continent,
      country: country ?? this.country,
      countryName: countryName ?? this.countryName,
      regionCode: regionCode ?? this.regionCode,
      region: region ?? this.region,
      city: city ?? this.city,
      district: district ?? this.district,
      postal: postal ?? this.postal,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timezone: timezone ?? this.timezone,
      asn: asn ?? this.asn,
      asName: asName ?? this.asName,
      isp: isp ?? this.isp,
      org: org ?? this.org,
      connectionType: connectionType ?? this.connectionType,
      userType: userType ?? this.userType,
      isAnycast: isAnycast ?? this.isAnycast,
      rawPayload: rawPayload ?? this.rawPayload,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    jobApplicationActivityId,
    ipAddress,
    continent,
    country,
    countryName,
    regionCode,
    region,
    city,
    district,
    postal,
    latitude,
    longitude,
    timezone,
    asn,
    asName,
    isp,
    org,
    connectionType,
    userType,
    isAnycast,
    rawPayload,
    createdAt,
    updatedAt,
  ];
}
