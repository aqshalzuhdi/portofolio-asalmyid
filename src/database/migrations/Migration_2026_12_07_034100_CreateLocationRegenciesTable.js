Migration.register({
    name: "2026_12_07_034100_create_location_regencies_table",

    up: function () {
        Schema.create("location_regencies", function (table) {
            table.id();
            table.foreignId("country_id");
            table.foreignId("province_id");
            table.string("code").unique();
            table.string("country_code").nullable();
            table.string("province_code");
            table.string("name");
            table.string("latitude").nullable();
            table.string("longitude").nullable();
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("location_regencies");
    }
});
