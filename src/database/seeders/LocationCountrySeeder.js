Seeder.register("LocationCountrySeeder", {
    run: function () {
        var rawCountries = LocationSeederHelper.fetchJson("countries");

        var rows = rawCountries.map(function (c, idx) {
            return {
                id: Number(c.id) || (idx + 1),
                name: String(c.name || "").trim(),
                iso3: c.iso3 ? String(c.iso3).trim().toUpperCase() : "",
                iso2: c.iso2 ? String(c.iso2).trim().toUpperCase() : "",
                numeric_code: c.numeric_code ? String(c.numeric_code).trim() : "",
                phonecode: c.phonecode ? String(c.phonecode).trim() : "",
                capital: c.capital ? String(c.capital).trim() : "",
                currency: c.currency ? String(c.currency).trim() : "",
                currency_name: c.currency_name ? String(c.currency_name).trim() : "",
                currency_symbol: c.currency_symbol ? String(c.currency_symbol).trim() : "",
                tld: c.tld ? String(c.tld).trim() : "",
                native: c.native ? String(c.native).trim() : "",
                region: c.region ? String(c.region).trim() : "",
                subregion: c.subregion ? String(c.subregion).trim() : "",
                nationality: c.nationality ? String(c.nationality).trim() : "",
                timezones: LocationSeederHelper.normalizeJson(c.timezones),
                translations: LocationSeederHelper.normalizeJson(c.translations),
                latitude: LocationSeederHelper.parseCoordinate(c.latitude),
                longitude: LocationSeederHelper.parseCoordinate(c.longitude),
                emoji: c.emoji ? String(c.emoji).trim() : "",
                emojiU: c.emojiU ? String(c.emojiU).trim() : ""
            };
        });

        var count = LocationSeederHelper.insertInChunks(LocationCountry, rows, 500);
        return { table: "location_countries", count: count };
    }
});
