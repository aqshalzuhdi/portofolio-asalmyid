Migration.register({
    name: "2026_12_08_050151_create_notifications_table",

    up: function () {
        Schema.create("notifications", function (table) {
            table.id();
            table.string("type");
            table.string("title");
            table.text("body");
            table.text("data_payload").nullable();
            table.integer("is_read").default(0);
            table.datetime("read_at").nullable();
            table.string("delivery_status").default("pending");
            table.integer("retry_count").default(0);
            table.text("last_error").nullable();
            table.datetime("sent_at").nullable();
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("notifications");
    }
});
