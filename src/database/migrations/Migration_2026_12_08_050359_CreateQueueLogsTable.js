Migration.register({
    name: "2026_12_08_050359_create_queue_logs_table",

    up: function () {
        Schema.create("queue_logs", function (table) {
            table.id();
            table.foreignId("job_id");
            table.string("handler");
            table.integer("attempt").default(0);
            table.string("event");
            table.text("message").nullable();
            table.integer("execution_ms").default(0);
            table.datetime("created_at");
        });
    },

    down: function () {
        Schema.dropIfExists("queue_logs");
    }
});
