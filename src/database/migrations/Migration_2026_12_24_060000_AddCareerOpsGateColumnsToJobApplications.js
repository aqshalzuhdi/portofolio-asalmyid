Migration.register({
    name: "2026_12_24_060000_add_career_ops_gate_columns_to_job_applications",

    up: function () {
        if (Schema.hasTable("job_applications")) {
            Schema.table("job_applications", function (table) {
                if (!Schema.hasColumn("job_applications", "external_job_hash")) {
                    table.string("external_job_hash").nullable();
                }
                if (!Schema.hasColumn("job_applications", "source_portal_key")) {
                    table.string("source_portal_key").nullable();
                }
                if (!Schema.hasColumn("job_applications", "source_apply_url")) {
                    table.text("source_apply_url").nullable();
                }
                if (!Schema.hasColumn("job_applications", "gate_status")) {
                    table.string("gate_status").nullable();
                }
                if (!Schema.hasColumn("job_applications", "gate_score")) {
                    table.string("gate_score").nullable();
                }
                if (!Schema.hasColumn("job_applications", "discovered_at")) {
                    table.string("discovered_at").nullable();
                }
            });
        }
    },

    down: function () {
        if (Schema.hasTable("job_applications")) {
            Schema.table("job_applications", function (table) {
                [
                    "external_job_hash",
                    "source_portal_key",
                    "source_apply_url",
                    "gate_status",
                    "gate_score",
                    "discovered_at"
                ].forEach(function (col) {
                    if (Schema.hasColumn("job_applications", col)) {
                        table.dropColumn(col);
                    }
                });
            });
        }
    }
});
