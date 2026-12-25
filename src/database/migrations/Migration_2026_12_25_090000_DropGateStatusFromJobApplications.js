Migration.register({
    name: "2026_12_25_090000_drop_gate_status_from_job_applications",

    up: function () {
        if (Schema.hasTable("job_applications") && Schema.hasColumn("job_applications", "gate_status")) {
            Schema.table("job_applications", function (table) {
                table.dropColumn("gate_status");
            });
        }
    },

    down: function () {
        if (Schema.hasTable("job_applications") && !Schema.hasColumn("job_applications", "gate_status")) {
            Schema.table("job_applications", function (table) {
                table.string("gate_status").nullable();
            });
        }
    }
});
