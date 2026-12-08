class NotificationDevice extends Model {
    constructor() {
        super();
        this.table = "notification_devices";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = false;

        this.guarded = [
            "id"
        ];

        this.hidden = [];

        this.casts = {
            provider_metadata: "json",
            is_active: "integer"
        };
    }

    user() {
        return this.belongsTo(User);
    }
}
