Migration.register({
    name: "2026_12_15_084558_add_cv_info_column_in_job_applications_table",

    up: function () {
        Schema.table("job_applications", function (table) {
            table.string("cv_origin_filename").after("cv_url");
            table.string("cv_ai_filename").after("cv_origin_filename");
            table.string("cv_ai_url").after("cv_ai_filename");
        });
    },

    down: function () {
        Schema.table("job_applications", function (table) {
            table.dropColumn("cv_origin_filename");
            table.dropColumn("cv_ai_filename");
            table.dropColumn("cv_ai_url");
        });
    }
});
