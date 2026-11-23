Migration.register({
  name: "2026_11_21_104404_add_linkedin_to_companies_table",

  up: function () {
    Schema.table("companies", function (table) {
      table.string("linkedin").after("website");
    });
  },

  down: function () {
    Schema.table("companies", function (table) {
      table.dropColumn("linkedin");
    });
  }
});
