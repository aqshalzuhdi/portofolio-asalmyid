class LocationRegency extends Model {
    constructor() {
        super();
        this.table = "location_regencies";
        this.timestamps = true;
        this.softDeletes = false;
        this.fillable = ["id", "country_id", "province_id", "code", "country_code", "province_code", "name", "latitude", "longitude"];
        this.casts = {
            id: "integer",
            country_id: "integer",
            province_id: "integer",
            code: "string",
            country_code: "string",
            province_code: "string",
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

    districts() {
        return this.hasMany(LocationDistrict, "regency_id", "id");
    }

    villages() {
        return this.hasMany(LocationVillage, "regency_id", "id");
    }
}
