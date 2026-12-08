Migration.register({
    name: "2026_12_08_050248_create_notification_devices_table",

    up: function () {
        Schema.create("notification_devices", function (table) {
            table.id();
            table.foreignId("user_id");
            table.string("device_id");
            table.string("provider").default("fcm");
            table.string("platform");
            table.text("token");
            table.text("provider_metadata").nullable();
            table.string("device_name").nullable();
            table.string("app_version").nullable();
            table.integer("is_active").default(1);
            table.datetime("last_used_at").nullable();
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("notification_devices");
    }
});
