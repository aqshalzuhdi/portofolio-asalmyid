class WorkExperience extends Model {
    constructor() {
        super();
        this.table = "work_experiences";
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

    work_experience_details() {
        return this.hasMany(WorkExperienceDetail);
    }
}
