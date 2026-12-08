class Notification extends Model {
    constructor() {
        super();
        this.table = "notifications";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = true;

        this.guarded = [
            "id"
        ];

        this.hidden = [
            "deleted_at"
        ];

        this.casts = {
            data_payload: "json",
            is_read: "integer",
            retry_count: "integer"
        };
    }
}
