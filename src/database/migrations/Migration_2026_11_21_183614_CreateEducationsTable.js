Migration.register({
    name: "2026_11_21_183614_create_educations_table",

    up: function () {
        Schema.create("educations", function (table) {
            table.id();
            table.string("institution");
            table.string("degree");
            table.string("major");
            table.string("location");
            table.string("start_date");
            table.string("end_date");
            table.decimal("gpa");
            table.text("description");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("educations");
    }
});
