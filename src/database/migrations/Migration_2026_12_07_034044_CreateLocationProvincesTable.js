Migration.register({
    name: "2026_12_07_034044_create_location_provinces_table",

    up: function () {
        Schema.create("location_provinces", function (table) {
            table.id();
            table.foreignId("country_id");
            table.string("code").unique();
            table.string("country_code").nullable();
            table.string("name");
            table.string("latitude").nullable();
            table.string("longitude").nullable();
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("location_provinces");
    }
});
