Migration.register({
    name: "2026_11_21_183538_create_job_applications_table",

    up: function () {
        Schema.create("job_applications", function (table) {
            table.id();
            table.string("job_identity");
            table.string("cv_url");
            table.foreignId("company_id");
            table.string("position");
            table.string("job_type");
            table.string("location");
            table.string("source");
            table.string("apply_in");
            table.date("applied_at");
            table.string("salary");
            table.text("notes");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("job_applications");
    }
});
