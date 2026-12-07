var LocationSeederHelper = {
    RAW_URLS: {
        countries: "https://raw.githubusercontent.com/aqshalzuhdi/locations-json/refs/heads/main/countries.json",
        provinces: "https://raw.githubusercontent.com/aqshalzuhdi/locations-json/refs/heads/main/provinces.json",
        regencies: "https://raw.githubusercontent.com/aqshalzuhdi/locations-json/refs/heads/main/regencies.json",
        districts: "https://raw.githubusercontent.com/aqshalzuhdi/locations-json/refs/heads/main/districts.json",
        villages: "https://raw.githubusercontent.com/aqshalzuhdi/locations-json/refs/heads/main/villages.json"
    },
    ALL_TABLES: [
        "location_villages",
        "location_districts",
        "location_regencies",
        "location_provinces",
        "location_countries"
    ],
    ALL_MIGRATIONS: [
        "2026_12_07_034025_create_location_countries_table",
        "2026_12_07_034044_create_location_provinces_table",
        "2026_12_07_034100_create_location_regencies_table",
        "2026_12_07_034109_create_location_districts_table",
        "2026_12_07_034115_create_location_villages_table"
    ],

    cleanJsonString: function (str) {
        return String(str || "")
            .replace(/^\uFEFF/, "")
            .replace(/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/g, "")
            .replace(/[\uD800-\uDBFF](?![\uDC00-\uDFFF])/g, "")
            .replace(/(^|[^\uD800-\uDBFF])[\uDC00-\uDFFF]/g, "$1")
            .trim();
    },

    sanitizeJsonTree: function (value) {
        var self = this;
        if (value === null || value === undefined) {
            return null;
        }
        if (typeof value === "string") {
            return self.cleanJsonString(value);
        }
        if (typeof value === "number") {
            return isFinite(value) ? value : null;
        }
        if (typeof value === "boolean") {
            return value;
        }
        if (Array.isArray(value)) {
            var cleanArr = [];
            for (var i = 0; i < value.length; i++) {
                cleanArr.push(self.sanitizeJsonTree(value[i]));
            }
            return cleanArr;
        }
        if (typeof value === "object") {
            var cleanObj = {};
            var keys = Object.keys(value);
            for (var k = 0; k < keys.length; k++) {
                var cleanKey = self.cleanJsonString(keys[k]);
                if (cleanKey !== "") {
                    cleanObj[cleanKey] = self.sanitizeJsonTree(value[keys[k]]);
                }
            }
            return cleanObj;
        }
        return null;
    },

    normalizeJson: function (input) {
        if (input === null || input === undefined || input === "") {
            return "";
        }

        var current = input;
        var maxDepth = 5;

        while (typeof current === "string" && maxDepth > 0) {
            var cleaned = this.cleanJsonString(current);
            if (cleaned === "") {
                return "";
            }
            var firstChar = cleaned.charAt(0);
            if (firstChar !== "{" && firstChar !== "[" && firstChar !== '"') {
                return "";
            }
            try {
                current = JSON.parse(cleaned);
            } catch (e) {
                return "";
            }
            maxDepth--;
        }

        if (current === null || typeof current !== "object" || current instanceof Date) {
            return "";
        }

        return this.sanitizeJsonTree(current);
    },

    rawCoordinate: function (val) {
        if (val === undefined || val === null) {
            return "";
        }
        return String(val).trim();
    },

    parseCoordinate: function (val) {
        return this.rawCoordinate(val);

        if (val === undefined || val === null || val === "") {
            return "";
        }
        if (typeof val === "number") {
            return isNaN(val) ? "" : val;
        }
        var normalized = String(val).trim().replace(",", ".");
        if (normalized === "") {
            return "";
        }
        var num = Number(normalized);
        return isNaN(num) ? "" : num;
    },

    freshTables: function (tablesToDrop, migrationsToReset) {
        var dropList = Array.isArray(tablesToDrop) && tablesToDrop.length > 0
            ? tablesToDrop
            : this.ALL_TABLES;
        var migList = Array.isArray(migrationsToReset) && migrationsToReset.length > 0
            ? migrationsToReset
            : this.ALL_MIGRATIONS;

        var ss = sheet();
        if (!ss.getSheetByName("_migrating_tmp")) {
            ss.insertSheet("_migrating_tmp");
        }

        for (var i = 0; i < dropList.length; i++) {
            Schema.dropIfExists(dropList[i]);
        }

        var repoSheet = ss.getSheetByName(Migrator.REPO_SHEET);
        if (repoSheet && repoSheet.getLastRow() >= 2) {
            var lastRow = repoSheet.getLastRow();
            var values = repoSheet.getRange(2, 1, lastRow - 1, 2).getValues();
            for (var r = values.length - 1; r >= 0; r--) {
                var migName = String(values[r][1] || "").trim();
                if (migList.indexOf(migName) !== -1) {
                    repoSheet.deleteRow(r + 2);
                }
            }
        }

        if (typeof invalidateAllCaches === "function") {
            invalidateAllCaches();
        }

        Migrator.run();
    },

    fetchJson: function (datasetKey) {
        var url = this.RAW_URLS[datasetKey] || (String(datasetKey || "").indexOf("http") === 0 ? datasetKey : "");
        if (!url) {
            throw new Error("URL dataset tidak ditemukan untuk key: " + datasetKey);
        }
        var res = UrlFetchApp.fetch(url, { muteHttpExceptions: true });
        if (res.getResponseCode() !== 200) {
            throw new Error("Gagal mengunduh " + url + " (HTTP " + res.getResponseCode() + ")");
        }
        var cleanBody = this.cleanJsonString(res.getContentText("UTF-8"));
        return JSON.parse(cleanBody);
    },

    insertInChunks: function (modelClass, rows, chunkSize) {
        var size = chunkSize || 2000;
        var total = 0;
        for (var i = 0; i < rows.length; i += size) {
            var slice = rows.slice(i, i + size);
            var res = modelClass.bulkCreate(slice);
            if (!res || !res.status) {
                throw new Error("Bulk insert gagal pada '" + modelClass.getTable() + "': " + (res && res.message));
            }
            total += res.count || slice.length;
        }
        return total;
    },

    buildIdMapFromModel: function (modelClass, fallbackDatasetKey) {
        var map = {};
        var existing = [];
        try {
            if (typeof modelClass !== "undefined" && typeof modelClass.all === "function") {
                existing = modelClass.all();
            }
        } catch (e) {
            existing = [];
        }

        if (Array.isArray(existing) && existing.length > 0) {
            for (var i = 0; i < existing.length; i++) {
                var item = existing[i];
                var code = item && item.code !== undefined ? String(item.code).trim() : "";
                var id = Number(item && item.id);
                if (code && !isNaN(id)) {
                    map[code] = id;
                }
            }
            return map;
        }

        if (fallbackDatasetKey) {
            var raw = this.fetchJson(fallbackDatasetKey);
            for (var j = 0; j < raw.length; j++) {
                var rItem = raw[j];
                var rCode = rItem && rItem.code !== undefined ? String(rItem.code).trim() : "";
                var rId = Number(rItem && rItem.id) || (j + 1);
                if (rCode) {
                    map[rCode] = rId;
                }
            }
        }
        return map;
    },

    getIndonesiaCountryId: function () {
        var existing = LocationCountry.where("iso2", "ID").first();
        if (existing && existing.id) {
            return Number(existing.id);
        }
        return 102;
    }
};
