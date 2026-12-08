Migration.register({
    name: "2026_12_08_050329_create_jobs_table",

    up: function () {
        Schema.create("jobs", function (table) {
            table.id();
            table.string("queue").default("default");
            table.string("handler");
            table.text("payload");
            table.string("status").default("pending");
            table.integer("attempts").default(0);
            table.integer("max_attempts").default(3);
            table.datetime("available_at");
            table.datetime("reserved_at").nullable();
            table.text("last_error").nullable();
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("jobs");
    }
});
