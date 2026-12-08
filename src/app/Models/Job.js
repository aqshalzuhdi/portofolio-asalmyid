class Job extends Model {
    constructor() {
        super();
        this.table = "jobs";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = false;

        this.guarded = [
            "id"
        ];

        this.hidden = [];

        this.casts = {
            payload: "json",
            attempts: "integer",
            max_attempts: "integer"
        };
    }

    queue_logs() {
        return this.hasMany(QueueLog);
    }
}
