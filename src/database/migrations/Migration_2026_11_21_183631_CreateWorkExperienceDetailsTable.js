Migration.register({
    name: "2026_11_21_183631_create_work_experience_details_table",

    up: function () {
        Schema.create("work_experience_details", function (table) {
            table.id();
            table.foreignId("work_experience_id");
            table.text("content");
            table.integer("display_order");
            table.boolean("visibility");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("work_experience_details");
    }
});
