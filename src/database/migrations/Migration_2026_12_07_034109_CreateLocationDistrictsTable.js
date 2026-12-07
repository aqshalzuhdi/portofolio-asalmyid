Migration.register({
    name: "2026_12_07_034109_create_location_districts_table",

    up: function () {
        Schema.create("location_districts", function (table) {
            table.id();
            table.foreignId("country_id");
            table.foreignId("province_id");
            table.foreignId("regency_id");
            table.string("code").unique();
            table.string("country_code").nullable();
            table.string("province_code");
            table.string("regency_code");
            table.string("name");
            table.string("latitude").nullable();
            table.string("longitude").nullable();
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("location_districts");
    }
});
