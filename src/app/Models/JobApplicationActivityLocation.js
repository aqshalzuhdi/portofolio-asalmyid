class JobApplicationActivityLocation extends Model {
    constructor() {
        super();
        this.table = "job_application_activity_locations";
        this.primaryKey = "id";
        this.timestamps = true;
        // this.softDeletes = true;

        // this.fillable = [];

        this.guarded = [
            "id"
        ];

        // this.hidden = [];

        this.casts = {
            raw_payload: "json"
        };
    }

    job_application_activity() {
        return this.belongsTo(JobApplicationActivity);
    }

    // items() {
    //     return this.hasMany(ItemModel);
    // }
}
