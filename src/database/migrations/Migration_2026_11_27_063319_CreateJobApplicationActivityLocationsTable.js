Migration.register({
    name: "2026_11_27_063319_create_job_application_activity_locations_table",

    up: function () {
        Schema.create("job_application_activity_locations", function (table) {
            table.id();
            table.foreignId("job_application_activity_id");
            table.string("ip_address");
            table.string("continent");
            table.string("country");
            table.string("country_name");
            table.string("region_code");
            table.string("region");
            table.string("city");
            table.string("district");
            table.string("postal");
            table.string("latitude");
            table.string("longitude");
            table.string("timezone");
            table.string("asn");
            table.string("as_name");
            table.string("isp");
            table.string("org");
            table.string("connection_type");
            table.string("user_type");
            table.string("is_anycast");
            table.string("raw_payload");
            table.timestamps();
        });
    },

    down: function () {
        Schema.dropIfExists("job_application_activity_locations");
    }
});
