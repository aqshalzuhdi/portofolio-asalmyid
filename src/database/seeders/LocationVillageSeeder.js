Seeder.register("LocationVillageSeeder", {
    run: function () {
        var villagesData = LocationSeederHelper.fetchJson("villages");
        var provinceIdByCode = LocationSeederHelper.buildIdMapFromModel(LocationProvince, "provinces");
        var regencyIdByCode = LocationSeederHelper.buildIdMapFromModel(LocationRegency, "regencies");
        var districtIdByCode = LocationSeederHelper.buildIdMapFromModel(LocationDistrict, "districts");
        var idCountryId = LocationSeederHelper.getIndonesiaCountryId();
        var idCountryCode = "ID";

        var rows = villagesData.map(function (v, idx) {
            var code = String(v.code).trim();
            var parts = code.split(".");
            var provCode = String(v.province_code || parts[0] || "").trim();
            var regCode = String(v.regency_code || (parts.length >= 2 ? parts[0] + "." + parts[1] : "")).trim();
            var distCode = String(v.district_code || (parts.length >= 3 ? parts[0] + "." + parts[1] + "." + parts[2] : "")).trim();
            return {
                id: Number(v.id) || (idx + 1),
                country_id: idCountryId,
                province_id: Number(v.province_id) || provinceIdByCode[provCode] || "",
                regency_id: Number(v.regency_id) || regencyIdByCode[regCode] || "",
                district_id: Number(v.district_id) || districtIdByCode[distCode] || "",
                code: code,
                country_code: idCountryCode,
                province_code: provCode,
                regency_code: regCode,
                district_code: distCode,
                name: String(v.name || "").trim(),
                postal_code: v.postal_code !== undefined && v.postal_code !== null ? String(v.postal_code).trim() : "",
                latitude: LocationSeederHelper.parseCoordinate(v.latitude),
                longitude: LocationSeederHelper.parseCoordinate(v.longitude)
            };
        });

        var count = LocationSeederHelper.insertInChunks(LocationVillage, rows, 5000);
        return { table: "location_villages", count: count };
    }
});
