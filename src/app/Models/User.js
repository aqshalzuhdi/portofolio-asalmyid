class User extends Model {
    constructor() {
        super();
        this.table = "users";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = true;

        this.guarded = ["id"];

        this.hidden = [
            "session",
            "session_expires_at",
            "password",
            "deleted_at",
        ];

        this.casts = {};
    }
}
