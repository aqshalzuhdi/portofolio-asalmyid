Seeder.register("LocationProvinceSeeder", {
    run: function () {
        var provincesData = LocationSeederHelper.fetchJson("provinces");
        var idCountryId = LocationSeederHelper.getIndonesiaCountryId();
        var idCountryCode = "ID";

        var rows = provincesData.map(function (p, idx) {
            return {
                id: Number(p.id) || (idx + 1),
                country_id: idCountryId,
                code: String(p.code).trim(),
                country_code: idCountryCode,
                name: String(p.name || "").trim(),
                latitude: LocationSeederHelper.parseCoordinate(p.latitude),
                longitude: LocationSeederHelper.parseCoordinate(p.longitude)
            };
        });

        var count = LocationSeederHelper.insertInChunks(LocationProvince, rows, 500);
        return { table: "location_provinces", count: count };
    }
});
