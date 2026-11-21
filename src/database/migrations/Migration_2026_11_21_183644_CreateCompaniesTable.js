Migration.register({
    name: "2026_11_21_183644_create_companies_table",

    up: function () {
        Schema.create("companies", function (table) {
            table.id();
            table.string("name");
            table.string("email");
            table.string("phone");
            table.string("website");
            table.string("industry");
            table.string("logo");
            table.text("address");
            table.text("description");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("companies");
    }
});
