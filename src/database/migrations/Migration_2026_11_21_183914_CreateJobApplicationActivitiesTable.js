Migration.register({
    name: "2026_11_21_183914_create_job_application_activities_table",

    up: function () {
        Schema.create("job_application_activities", function (table) {
            table.id();
            table.foreignId("job_application_id");
            table.string("ip_address");
            table.string("activity_type");
            table.string("path");
            table.text("user_agent");
            table.text("notes");
            table.datetime("activity_date");
            table.integer("status");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("job_application_activities");
    }
});
