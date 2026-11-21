Migration.register({
    name: "2026_11_21_183551_create_job_application_sections_table",

    up: function () {
        Schema.create("job_application_sections", function (table) {
            table.id();
            table.foreignId("job_application_id");
            table.string("section_type");
            table.string("title");
            table.integer("display_order");
            table.boolean("visibility");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("job_application_sections");
    }
});
