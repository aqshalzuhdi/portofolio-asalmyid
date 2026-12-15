class JobApplication extends Model {
    constructor() {
        super();
        this.table = "job_applications";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = true;

        // this.fillable = [];

        this.guarded = [
            "id"
        ];

        this.hidden = [
            "deleted_at"
        ];

        this.casts = {};
    }

    company() {
        return this.belongsTo(Company);
    }

    job_application_sections() {
        return this.hasMany(JobApplicationSection);
    }

    job_application_activities() {
        return this.hasMany(JobApplicationActivity);
    }

    tailoredCvs() {
        return this.hasMany(JobApplicationTailoredCv, 'job_application_id');
    }
}
