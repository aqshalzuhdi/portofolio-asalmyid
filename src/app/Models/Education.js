class Education extends Model {
    constructor() {
        super();
        this.table = "educations";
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
}
