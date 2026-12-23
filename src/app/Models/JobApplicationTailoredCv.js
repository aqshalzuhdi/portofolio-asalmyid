class JobApplicationTailoredCv extends Model {
    constructor() {
        super();
        this.table = 'job_application_tailored_cvs';
        this.timestamps = true;
        this.softDeletes = true;
        this.fillable = [
            'job_application_id',
            'request_id',
            'module',
            'is_async',
            'generate_pdf',
            'username',
            'status',
            'reference_format',
            'model',
            'model_scope',
            'company',
            'role',
            'fit_summary',
            'match_score',
            'gaps',
            'answers',
            'cover_letter',
            'linkedin_recruiter_note',
            'hiring_manager_cold_email_subject',
            'outreach',
            'cv_payload',
            'tailored_cv_markdown',
            'cv_pdf_file_name',
            'cv_pdf_file_id',
            'cv_pdf_url',
            'cover_letter_pdf_file_name',
            'cover_letter_pdf_file_id',
            'cover_letter_pdf_url',
            'error_message',
            'pdf_errors',
            'generated_at',
        ];
    }

    jobApplication() {
        return this.belongsTo(JobApplication, 'job_application_id');
    }
}
