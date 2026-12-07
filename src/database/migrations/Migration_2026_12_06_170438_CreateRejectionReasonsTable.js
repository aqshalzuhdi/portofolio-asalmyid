Migration.register({
    name: "2026_12_06_100600_create_rejection_reasons_table",

    up: function () {
        Schema.create("rejection_reasons", function (table) {
            table.id();
            table.string("code");
            table.string("label");
            table.text("keywords");
            table.boolean("is_actionable");
            table.boolean("is_active");
            table.integer("sort_order");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("rejection_reasons");
    }
});
