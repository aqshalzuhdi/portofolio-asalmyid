Migration.register({
    name: "2026_11_21_183606_create_skills_table",

    up: function () {
        Schema.create("skills", function (table) {
            table.id();
            table.string("category");
            table.string("name");
            table.string("image");
            table.text("description");
            table.boolean("is_active");
            table.timestamps();
            table.softDeletes();
        });
    },

    down: function () {
        Schema.dropIfExists("skills");
    }
});
