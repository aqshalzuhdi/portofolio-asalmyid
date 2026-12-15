Migration.register({
    name: "2026_12_15_092837_create_job_application_tailored_cvs_table",

    up: function () {
        Schema.create('job_application_tailored_cvs', (table) => {
            table.id();
            table.integer('job_application_id');
            table.string('request_id');
            table.string('status');
            table.string('reference_format');
            table.string('model');
            table.string('model_scope');
            table.string('company');
            table.string('role');
            table.text('fit_summary');
            table.decimal('match_score');
            table.text('gaps');
            table.text('answers');
            table.text('cover_letter');
            table.text('linkedin_recruiter_note');
            table.string('hiring_manager_cold_email_subject');
            table.text('outreach');
            table.text('tailored_cv_markdown');
            table.string('cv_pdf_file_name');
            table.string('cv_pdf_file_id');
            table.string('cv_pdf_url');
            table.string('cover_letter_pdf_file_name');
            table.string('cover_letter_pdf_file_id');
            table.string('cover_letter_pdf_url');
            table.text('error_message');
            table.text('pdf_errors');
            table.string('generated_at');
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("job_application_tailored_cvs");
    }
});
