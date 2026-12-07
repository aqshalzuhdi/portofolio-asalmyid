class RejectionReason extends Model {
    constructor() {
        super();
        this.table = "rejection_reasons";
        this.primaryKey = "id";
        this.timestamps = true;
        this.softDeletes = true;

        this.fillable = [
            "code",
            "label",
            "keywords",
            "is_actionable",
            "is_active",
            "sort_order"
        ];

        this.hidden = [
            "deleted_at"
        ];

        this.casts = {
            is_actionable: "boolean",
            is_active: "boolean",
            sort_order: "integer"
        };
    }
}
