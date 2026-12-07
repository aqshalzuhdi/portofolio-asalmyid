Seeder.register("LocationSeeder", {
    run: function () {
        LocationSeederHelper.freshTables();

        return [
            Seeder.call("LocationCountrySeeder"),
            Seeder.call("LocationProvinceSeeder"),
            Seeder.call("LocationRegencySeeder"),
            Seeder.call("LocationDistrictSeeder"),
            Seeder.call("LocationVillageSeeder")
        ];
    }
});
