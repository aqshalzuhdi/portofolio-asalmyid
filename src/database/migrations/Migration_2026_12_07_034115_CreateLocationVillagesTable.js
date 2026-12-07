Migration.register({
    name: "2026_12_07_034115_create_location_villages_table",

    up: function () {
        Schema.create("location_villages", function (table) {
            table.id();
            table.foreignId("country_id");
            table.foreignId("province_id");
            table.foreignId("regency_id");
            table.foreignId("district_id");
            table.string("code").unique();
            table.string("country_code").nullable();
            table.string("province_code");
            table.string("regency_code");
            table.string("district_code");
            table.string("name");
            table.string("postal_code").nullable();
            table.string("latitude").nullable();
            table.string("longitude").nullable();
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("location_villages");
    }
});
