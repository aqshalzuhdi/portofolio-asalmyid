class JobApplicationSection extends Model {
    constructor() {
        super();
        this.table = "job_application_sections";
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

    job_application_section_items() {
        return this.hasMany(JobApplicationSectionItem);
    }
}
