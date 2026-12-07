class LocationCountry extends Model {
    constructor() {
        super();
        this.table = "location_countries";
        this.timestamps = true;
        this.softDeletes = false;
        this.fillable = [
            "id",
            "name",
            "iso3",
            "iso2",
            "numeric_code",
            "phonecode",
            "capital",
            "currency",
            "currency_name",
            "currency_symbol",
            "tld",
            "native",
            "region",
            "subregion",
            "nationality",
            "timezones",
            "translations",
            "latitude",
            "longitude",
            "emoji",
            "emojiU"
        ];
        this.casts = {
            id: "integer",
            name: "string",
            iso3: "string",
            iso2: "string",
            numeric_code: "string",
            phonecode: "string",
            capital: "string",
            currency: "string",
            currency_name: "string",
            currency_symbol: "string",
            tld: "string",
            native: "string",
            region: "string",
            subregion: "string",
            nationality: "string",
            timezones: "json",
            translations: "json",
            latitude: "string",
            longitude: "string",
            emoji: "string",
            emojiU: "string"
        };
    }

    provinces() {
        return this.hasMany(LocationProvince, "country_id", "id");
    }

    regencies() {
        return this.hasMany(LocationRegency, "country_id", "id");
    }

    districts() {
        return this.hasMany(LocationDistrict, "country_id", "id");
    }

    villages() {
        return this.hasMany(LocationVillage, "country_id", "id");
    }
}
