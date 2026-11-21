Migration.register({
    name: "2026_11_21_183621_create_work_experiences_table",

    up: function () {
        Schema.create("work_experiences", function (table) {
            table.id();
            table.foreignId("company_id");
            table.string("position");
            table.string("employment_type");
            table.string("location");
            table.string("start_date");
            table.string("end_date");
            table.boolean("is_current");
            table.text("description");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("work_experiences");
    }
});
