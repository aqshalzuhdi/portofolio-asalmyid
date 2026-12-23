Migration.register({
    name: "2026_12_23_083500_alter_career_ops_table",

    up: function () {
        if (Schema.hasTable("job_application_tailored_cvs")) {
            Schema.table("job_application_tailored_cvs", function (table) {
                if (!Schema.hasColumn("job_application_tailored_cvs", "module")) {
                    table.string("module").after("request_id").nullable();
                }
                if (!Schema.hasColumn("job_application_tailored_cvs", "is_async")) {
                    table.boolean("is_async").after("module").nullable();
                }
                if (!Schema.hasColumn("job_application_tailored_cvs", "generate_pdf")) {
                    table.boolean("generate_pdf").after("is_async").nullable();
                }
                if (!Schema.hasColumn("job_application_tailored_cvs", "username")) {
                    table.string("username").after("generate_pdf").nullable();
                }
                if (!Schema.hasColumn("job_application_tailored_cvs", "cv_payload")) {
                    table.text("cv_payload").after("outreach").nullable();
                }
            });
        }

        if (Schema.hasTable("job_applications")) {
            Schema.table("job_applications", function (table) {
                if (!Schema.hasColumn("job_applications", "cover_letter_ai_filename")) {
                    table.string("cover_letter_ai_filename").after("cv_ai_url").nullable();
                }
                if (!Schema.hasColumn("job_applications", "cover_letter_ai_url")) {
                    table.string("cover_letter_ai_url").after("cover_letter_ai_filename").nullable();
                }
            });
        }
    },

    down: function () {
        if (Schema.hasTable("job_application_tailored_cvs")) {
            Schema.table("job_application_tailored_cvs", function (table) {
                ["module", "is_async", "generate_pdf", "username", "cv_payload"].forEach(function (col) {
                    if (Schema.hasColumn("job_application_tailored_cvs", col)) {
                        table.dropColumn(col);
                    }
                });
            });
        }

        if (Schema.hasTable("job_applications")) {
            Schema.table("job_applications", function (table) {
                ["cover_letter_ai_filename", "cover_letter_ai_url"].forEach(function (col) {
                    if (Schema.hasColumn("job_applications", col)) {
                        table.dropColumn(col);
                    }
                });
            });
        }
    }
});
