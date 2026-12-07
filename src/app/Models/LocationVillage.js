class LocationVillage extends Model {
    constructor() {
        super();
        this.table = "location_villages";
        this.timestamps = true;
        this.softDeletes = false;
        this.fillable = [
            "id",
            "country_id",
            "province_id",
            "regency_id",
            "district_id",
            "code",
            "country_code",
            "province_code",
            "regency_code",
            "district_code",
            "name",
            "postal_code",
            "latitude",
            "longitude"
        ];
        this.casts = {
            id: "integer",
            country_id: "integer",
            province_id: "integer",
            regency_id: "integer",
            district_id: "integer",
            code: "string",
            country_code: "string",
            province_code: "string",
            regency_code: "string",
            district_code: "string",
            postal_code: "string",
            latitude: "string",
            longitude: "string"
        };
    }

    country() {
        return this.belongsTo(LocationCountry, "country_id", "id");
    }

    province() {
        return this.belongsTo(LocationProvince, "province_id", "id");
    }

    regency() {
        return this.belongsTo(LocationRegency, "regency_id", "id");
    }

    district() {
        return this.belongsTo(LocationDistrict, "district_id", "id");
    }
}
