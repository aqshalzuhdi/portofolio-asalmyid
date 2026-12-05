class Company extends Model {
    constructor() {
        super();
        this.table = "companies";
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
