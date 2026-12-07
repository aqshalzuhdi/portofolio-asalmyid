Seeder.register("LocationDistrictSeeder", {
    run: function () {
        var districtsData = LocationSeederHelper.fetchJson("districts");
        var provinceIdByCode = LocationSeederHelper.buildIdMapFromModel(LocationProvince, "provinces");
        var regencyIdByCode = LocationSeederHelper.buildIdMapFromModel(LocationRegency, "regencies");
        var idCountryId = LocationSeederHelper.getIndonesiaCountryId();
        var idCountryCode = "ID";

        var rows = districtsData.map(function (d, idx) {
            var code = String(d.code).trim();
            var parts = code.split(".");
            var provCode = String(d.province_code || parts[0] || "").trim();
            var regCode = String(d.regency_code || (parts.length >= 2 ? parts[0] + "." + parts[1] : "")).trim();
            return {
                id: Number(d.id) || (idx + 1),
                country_id: idCountryId,
                province_id: Number(d.province_id) || provinceIdByCode[provCode] || "",
                regency_id: Number(d.regency_id) || regencyIdByCode[regCode] || "",
                code: code,
                country_code: idCountryCode,
                province_code: provCode,
                regency_code: regCode,
                name: String(d.name || "").trim(),
                latitude: LocationSeederHelper.parseCoordinate(d.latitude),
                longitude: LocationSeederHelper.parseCoordinate(d.longitude)
            };
        });

        var count = LocationSeederHelper.insertInChunks(LocationDistrict, rows, 2000);
        return { table: "location_districts", count: count };
    }
});
