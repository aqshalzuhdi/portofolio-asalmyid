Migration.register({
    name: "2026_11_21_183600_create_job_application_section_items_table",

    up: function () {
        Schema.create("job_application_section_items", function (table) {
            table.id();
            table.foreignId("job_application_section_id");
            table.string("item_type");
            table.text("content");
            table.integer("display_order");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("job_application_section_items");
    }
});
