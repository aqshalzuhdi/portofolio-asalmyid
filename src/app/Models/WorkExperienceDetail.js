class WorkExperienceDetail extends Model {
    constructor() {
        super();
        this.table = "work_experience_details";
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

    work_experience() {
        return this.belongsTo(WorkExperience);
    }
}
