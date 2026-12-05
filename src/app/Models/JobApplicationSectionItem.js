class JobApplicationSectionItem extends Model {
    constructor() {
        super();
        this.table = "job_application_section_items";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = true;

        // this.fillable = [];

        this.guarded = ["id"];

        this.hidden = [
            "deleted_at"
        ];

        this.casts = {};
    }

    job_application_section() {
        return this.belongsTo(JobApplicationSection);
    }

    // items() {
    //     return this.hasMany(ItemModel);
    // }
}
