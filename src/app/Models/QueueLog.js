class QueueLog extends Model {
    constructor() {
        super();
        this.table = "queue_logs";
        this.primaryKey = "id";
        this.timestamps = false;
        this.softDeletes = false;

        this.guarded = [
            "id"
        ];

        this.hidden = [];

        this.casts = {
            attempt: "integer",
            execution_ms: "integer"
        };
    }

    job() {
        return this.belongsTo(Job);
    }
}
