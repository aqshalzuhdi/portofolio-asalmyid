class LocationProvince extends Model {
    constructor() {
        super();
        this.table = "location_provinces";
        this.timestamps = true;
        this.softDeletes = false;
        this.fillable = ["id", "country_id", "code", "country_code", "name", "latitude", "longitude"];
        this.casts = {
            id: "integer",
            country_id: "integer",
            code: "string",
            country_code: "string",
            latitude: "string",
            longitude: "string"
        };
    }

    country() {
        return this.belongsTo(LocationCountry, "country_id", "id");
    }

    regencies() {
        return this.hasMany(LocationRegency, "province_id", "id");
    }

    districts() {
        return this.hasMany(LocationDistrict, "province_id", "id");
    }

    villages() {
        return this.hasMany(LocationVillage, "province_id", "id");
    }
}
