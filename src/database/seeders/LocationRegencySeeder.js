Seeder.register("LocationRegencySeeder", {
    run: function () {
        var regenciesData = LocationSeederHelper.fetchJson("regencies");
        var provinceIdByCode = LocationSeederHelper.buildIdMapFromModel(LocationProvince, "provinces");
        var idCountryId = LocationSeederHelper.getIndonesiaCountryId();
        var idCountryCode = "ID";

        var rows = regenciesData.map(function (r, idx) {
            var code = String(r.code).trim();
            var provCode = String(r.province_code || code.split(".")[0]).trim();
            return {
                id: Number(r.id) || (idx + 1),
                country_id: idCountryId,
                province_id: Number(r.province_id) || provinceIdByCode[provCode] || "",
                code: code,
                country_code: idCountryCode,
                province_code: provCode,
                name: String(r.name || "").trim(),
                latitude: LocationSeederHelper.parseCoordinate(r.latitude),
                longitude: LocationSeederHelper.parseCoordinate(r.longitude)
            };
        });

        var count = LocationSeederHelper.insertInChunks(LocationRegency, rows, 1000);
        return { table: "location_regencies", count: count };
    }
});
