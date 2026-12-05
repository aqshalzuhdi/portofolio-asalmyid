class JobApplicationActivity extends Model {
    constructor() {
        super();
        this.table = "job_application_activities";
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

    job_application() {
        return this.belongsTo(JobApplication);
    }

    job_application_activity_location() {
        return this.hasOne(JobApplicationActivityLocation);
    }

    job_application_activity_locations() {
        return this.hasMany(JobApplicationActivityLocation);
    }
}
