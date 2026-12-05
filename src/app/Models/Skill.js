class Skill extends Model {
    constructor() {
        super();
        this.table = "skills";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = true;

        this.guarded = ["id"];

        this.hidden = [
            "deleted_at",
        ];

        this.casts = {};
    }
}
