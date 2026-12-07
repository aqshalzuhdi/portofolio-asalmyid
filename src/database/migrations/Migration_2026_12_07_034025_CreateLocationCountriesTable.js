Migration.register({
    name: "2026_12_07_034025_create_location_countries_table",

    up: function () {
        Schema.create("location_countries", function (table) {
            table.id();
            table.string("name");
            table.string("iso3").nullable();
            table.string("iso2").nullable();
            table.string("numeric_code").nullable();
            table.string("phonecode").nullable();
            table.string("capital").nullable();
            table.string("currency").nullable();
            table.string("currency_name").nullable();
            table.string("currency_symbol").nullable();
            table.string("tld").nullable();
            table.string("native").nullable();
            table.string("region").nullable();
            table.string("subregion").nullable();
            table.string("nationality").nullable();
            table.text("timezones").nullable();
            table.text("translations").nullable();
            table.string("latitude").nullable();
            table.string("longitude").nullable();
            table.string("emoji").nullable();
            table.string("emojiU").nullable();
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("location_countries");
    }
});
