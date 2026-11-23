/**
 * ============================================================================
 * CODE GENERATOR (Batch Module & Single File Scaffolder for GAS)
 * ============================================================================
 * Cara pakai dari Web Editor GAS:
 * 1. Cukup isi `GENERATOR_TARGET.module` (misal: "Project"), lalu Run salah satu:
 *    - `generateModule`     -> Bikin Migration + Seeder + Controller sekaligus
 *    - `generateMigration`  -> Otomatis bikin `CreateProjectsTable`
 *    - `generateSeeder`     -> Otomatis bikin `ProjectSeeder`
 *    - `generateController` -> Otomatis bikin `ProjectController`
 * 2. Jika butuh nama kustom (misal alter table), isi field spesifiknya
 *    (`migration` / `seeder` / `controller`) untuk menimpa nilai `module`.
 */
var GENERATOR_TARGET = {
  module: "", // Sumber utama (cukup isi ini untuk operasi standar)
  migration: "Company",     // Opsional override, misal: "AddLinkedinToCompaniesTable"
  seeder: "",        // Opsional override, misal: "AdminUserSeeder"
  controller: ""     // Opsional override, misal: "ReportController"
};

var CodeGenerator = {
  API_BASE: "https://script.googleapis.com/v1/projects/",

  /**
   * Generate Migration + Seeder + Controller sekaligus untuk 1 modul
   */
  module: function (rawModuleName) {
    var entityPascal = this._resolveBaseEntity(rawModuleName || GENERATOR_TARGET.module);
    if (!entityPascal) {
      throw new Error("Nama module tidak boleh kosong. Isi GENERATOR_TARGET.module terlebih dahulu.");
    }

    var tableName = this._pluralizeSnake(this._toSnakeCase(entityPascal));
    var tablePascal = this._toPascalCase(tableName);

    var filesToCreate = [
      this._prepareMigrationFile("Create" + tablePascal + "Table", 0),
      this._prepareSeederFile(entityPascal + "Seeder"),
      this._prepareControllerFile(entityPascal + "Controller", { sheet: tableName })
    ];

    var result = this._createProjectFiles(filesToCreate);

    Logger.log("=== MODULE SCAFFOLDING SELESAI (" + entityPascal + ") ===");
    Logger.log('Daftarkan di Routes.gs -> Route.resource("' + tableName + '", "' + entityPascal + 'Controller");');
    return result;
  },

  migration: function (rawName) {
    var target = String(rawName || GENERATOR_TARGET.migration || "").trim();

    // Fallback otomatis ke GENERATOR_TARGET.module -> Create<Plural>Table
    if (!target && GENERATOR_TARGET.module) {
      var entityPascal = this._resolveBaseEntity(GENERATOR_TARGET.module);
      var tablePascal = this._toPascalCase(this._pluralizeSnake(this._toSnakeCase(entityPascal)));
      target = "Create" + tablePascal + "Table";
    }

    if (!target) {
      throw new Error("Isi GENERATOR_TARGET.module atau GENERATOR_TARGET.migration terlebih dahulu.");
    }

    var fileSpec = this._prepareMigrationFile(target, 0);
    return this._createProjectFiles([fileSpec]);
  },

  seeder: function (rawName) {
    var target = String(rawName || GENERATOR_TARGET.seeder || GENERATOR_TARGET.module || "").trim();
    if (!target) {
      throw new Error("Isi GENERATOR_TARGET.module atau GENERATOR_TARGET.seeder terlebih dahulu.");
    }

    var fileSpec = this._prepareSeederFile(target);
    return this._createProjectFiles([fileSpec]);
  },

  controller: function (rawName, options) {
    var target = String(rawName || GENERATOR_TARGET.controller || GENERATOR_TARGET.module || "").trim();
    if (!target) {
      throw new Error("Isi GENERATOR_TARGET.module atau GENERATOR_TARGET.controller terlebih dahulu.");
    }

    var fileSpec = this._prepareControllerFile(target, options);
    var result = this._createProjectFiles([fileSpec]);

    if (fileSpec.meta && fileSpec.meta.routeSuggestion) {
      Logger.log("Daftarkan di Routes.gs -> " + fileSpec.meta.routeSuggestion);
    }
    return result;
  },

  /**
   * ==========================================================================
   * FILE SPEC BUILDERS
   * ==========================================================================
   */
  _resolveBaseEntity: function (rawInput) {
    var clean = String(rawInput || "").trim();
    if (!clean) return "";
    return this._toPascalCase(clean).replace(/(Controller|Seeder)$/, "");
  },

  _prepareMigrationFile: function (rawName, offsetSeconds) {
    var pascalName = this._toPascalCase(rawName);
    var snakeName = this._toSnakeCase(pascalName);
    var dateObj = new Date(Date.now() + (offsetSeconds || 0) * 1000);
    var timestamp = Utilities.formatDate(dateObj, Session.getScriptTimeZone(), "yyyy_MM_dd_HHmmss");

    var migrationId = timestamp + "_" + snakeName;
    var gasFileName = "Migration_" + timestamp + "_" + pascalName;

    return {
      name: gasFileName,
      source: this._buildMigrationTemplate(migrationId, snakeName),
      meta: { migrationId: migrationId }
    };
  },

  _prepareSeederFile: function (rawName) {
    var baseEntity = this._resolveBaseEntity(rawName);
    var pascalName = baseEntity + "Seeder";
    var tableName = this._pluralizeSnake(this._toSnakeCase(baseEntity));
    var gasFileName = "Seeder_" + baseEntity;

    return {
      name: gasFileName,
      source: this._buildSeederTemplate(pascalName, tableName),
      meta: { seeder: pascalName, table: tableName }
    };
  },

  _prepareControllerFile: function (rawName, options) {
    var opts = options || {};
    var baseEntity = this._resolveBaseEntity(rawName);
    var pascalName = baseEntity + "Controller";
    var tableName = opts.sheet || this._pluralizeSnake(this._toSnakeCase(baseEntity));
    var gasFileName = "Controller_" + baseEntity;
    var sourceCode = opts.plain
      ? this._buildPlainControllerTemplate(pascalName)
      : this._buildResourceControllerTemplate(pascalName, tableName);

    return {
      name: gasFileName,
      source: sourceCode,
      meta: {
        controller: pascalName,
        routeSuggestion: 'Route.resource("' + tableName + '", "' + pascalName + '");'
      }
    };
  },

  /**
   * ==========================================================================
   * SOURCE CODE TEMPLATES
   * ==========================================================================
   */
  _buildMigrationTemplate: function (migrationId, snakeName) {
    var createMatch = snakeName.match(/^create_(.+)_table$/);
    var addColMatch = snakeName.match(/^add_(.+)_to_(.+)_table$/);
    var dropColMatch = snakeName.match(/^(?:drop|remove)_(.+)_from_(.+)_table$/);

    if (createMatch) {
      var tableName = createMatch[1];
      return [
        'Migration.register({',
        '  name: "' + migrationId + '",',
        '',
        '  up: function () {',
        '    Schema.create("' + tableName + '", function (table) {',
        '      table.id();',
        '      // table.string("name");',
        '      table.timestamps();',
        '      table.softDeletes();',
        '    });',
        '  },',
        '',
        '  down: function () {',
        '    Schema.dropIfExists("' + tableName + '");',
        '  }',
        '});',
        ''
      ].join("\n");
    }

    if (addColMatch) {
      var colName = addColMatch[1];
      var targetTable = addColMatch[2];
      return [
        'Migration.register({',
        '  name: "' + migrationId + '",',
        '',
        '  up: function () {',
        '    Schema.table("' + targetTable + '", function (table) {',
        '      table.string("' + colName + '"); // Opsional: .after("kolom_sebelumnya").default("")',
        '    });',
        '  },',
        '',
        '  down: function () {',
        '    Schema.table("' + targetTable + '", function (table) {',
        '      table.dropColumn("' + colName + '");',
        '    });',
        '  }',
        '});',
        ''
      ].join("\n");
    }

    if (dropColMatch) {
      var droppedCol = dropColMatch[1];
      var fromTable = dropColMatch[2];
      return [
        'Migration.register({',
        '  name: "' + migrationId + '",',
        '',
        '  up: function () {',
        '    Schema.table("' + fromTable + '", function (table) {',
        '      table.dropColumn("' + droppedCol + '");',
        '    });',
        '  },',
        '',
        '  down: function () {',
        '    Schema.table("' + fromTable + '", function (table) {',
        '      table.string("' + droppedCol + '");',
        '    });',
        '  }',
        '});',
        ''
      ].join("\n");
    }

    return [
      'Migration.register({',
      '  name: "' + migrationId + '",',
      '',
      '  up: function () {',
      '    Schema.table("nama_tabel", function (table) {',
      '      // table.string("kolom_baru").after("id");',
      '      // table.renameColumn("kolom_lama", "kolom_baru");',
      '      // table.dropColumn("kolom_hapus");',
      '    });',
      '  },',
      '',
      '  down: function () {',
      '    Schema.table("nama_tabel", function (table) {',
      '      // Kembalikan perubahan di sini',
      '    });',
      '  }',
      '});',
      ''
    ].join("\n");
  },

  _buildSeederTemplate: function (seederName, tableName) {
    return [
      'Seeder.register("' + seederName + '", {',
      '  run: function () {',
      '    var records = [',
      '      // { name: "Contoh Data" }',
      '    ];',
      '',
      '    var seeded = [];',
      '    for (var i = 0; i < records.length; i++) {',
      '      var res = create("' + tableName + '", { data: records[i] });',
      '      if (!res.status) {',
      '        throw new Error("Gagal seed ' + tableName + ': " + res.message);',
      '      }',
      '      seeded.push(res.data);',
      '    }',
      '',
      '    return { table: "' + tableName + '", count: seeded.length };',
      '  }',
      '});',
      ''
    ].join("\n");
  },

  _buildResourceControllerTemplate: function (controllerName, tableName) {
    return [
      '/**',
      ' * ============================================================================',
      ' * ' + controllerName.replace(/([A-Z])/g, " $1").trim().toUpperCase(),
      ' * ============================================================================',
      ' */',
      'var ' + controllerName + ' = BaseController.init({',
      '  sheet: "' + tableName + '",',
      '  with: []',
      '',
      '  // Contoh override method individual:',
      '  // store: function (ctx) {',
      '  //   return this.superStore(ctx);',
      '  // }',
      '});',
      ''
    ].join("\n");
  },

  _buildPlainControllerTemplate: function (controllerName) {
    return [
      '/**',
      ' * ============================================================================',
      ' * ' + controllerName.replace(/([A-Z])/g, " $1").trim().toUpperCase() + ' (Standalone)',
      ' * ============================================================================',
      ' */',
      'var ' + controllerName + ' = {',
      '  index: function (ctx) {',
      '    return { status: true, data: [] };',
      '  }',
      '};',
      ''
    ].join("\n");
  },

  /**
   * ==========================================================================
   * BATCH APPS SCRIPT PROJECT WRITER (1x GET + 1x PUT)
   * ==========================================================================
   */
  _createProjectFiles: function (newFiles) {
    var scriptId = ScriptApp.getScriptId();
    var token = ScriptApp.getOAuthToken();
    var endpoint = this.API_BASE + scriptId + "/content";

    var getRes = UrlFetchApp.fetch(endpoint, {
      method: "get",
      headers: { Authorization: "Bearer " + token },
      muteHttpExceptions: true
    });

    if (getRes.getResponseCode() !== 200) {
      throw new Error(
        "Gagal membaca proyek Apps Script (" + getRes.getResponseCode() + "): " +
        getRes.getContentText()
      );
    }

    var projectData = JSON.parse(getRes.getContentText());
    var files = (projectData.files || []).map(function (f) {
      return { name: f.name, type: f.type, source: f.source };
    });

    var existingNames = {};
    files.forEach(function (f) { existingNames[f.name] = true; });

    var pendingNames = [];
    var skipped = [];

    newFiles.forEach(function (item) {
      if (existingNames[item.name]) {
        skipped.push(item.name + ".gs");
        Logger.log("[SKIPPED] File sudah ada: " + item.name + ".gs");
        return;
      }

      files.push({
        name: item.name,
        type: "SERVER_JS",
        source: item.source
      });
      existingNames[item.name] = true;
      pendingNames.push(item.name);
    });

    if (pendingNames.length === 0) {
      return { status: true, created: [], skipped: skipped };
    }

    var putRes = UrlFetchApp.fetch(endpoint, {
      method: "put",
      contentType: "application/json",
      headers: { Authorization: "Bearer " + token },
      payload: JSON.stringify({ files: files }),
      muteHttpExceptions: true
    });

    if (putRes.getResponseCode() !== 200) {
      throw new Error(
        "Gagal menyimpan file ke proyek (" + putRes.getResponseCode() + "): " + putRes.getContentText()
      );
    }

    // Verifikasi langsung dari response server Google bahwa file tercatat
    var savedPayload = JSON.parse(putRes.getContentText());
    var savedMap = {};
    (savedPayload.files || []).forEach(function (f) { savedMap[f.name] = true; });

    var created = [];
    pendingNames.forEach(function (name) {
      if (savedMap[name]) {
        created.push(name + ".gs");
        Logger.log("[CONFIRMED CREATED] " + name + ".gs — silakan tekan F5 di browser.");
      } else {
        Logger.log("[WARNING] " + name + ".gs tidak ditemukan pada response server.");
      }
    });

    return { status: true, created: created, skipped: skipped };
  },

  _toPascalCase: function (str) {
    return str
      .replace(/[^a-zA-Z0-9]+/g, " ")
      .trim()
      .split(/\s+/)
      .map(function (word) {
        return word.charAt(0).toUpperCase() + word.slice(1);
      })
      .join("");
  },

  _toSnakeCase: function (str) {
    return str
      .replace(/([a-z0-9])([A-Z])/g, "$1_$2")
      .replace(/[^a-zA-Z0-9]+/g, "_")
      .replace(/^_+|_+$/g, "")
      .toLowerCase();
  },

  _pluralizeSnake: function (singular) {
    if (/[^aeiou]y$/.test(singular)) {
      return singular.replace(/y$/, "ies");
    }
    if (/(s|x|z|ch|sh)$/.test(singular)) {
      return singular + "es";
    }
    return singular + "s";
  }
};

/**
 * ============================================================================
 * TOP-LEVEL GENERATOR RUNNERS (Pilih dari Dropdown Toolbar Web Editor GAS)
 * ============================================================================
 */
function generateModule(name) {
  return CodeGenerator.module(name);
}

function generateMigration(name) {
  return CodeGenerator.migration(name);
}

function generateSeeder(name) {
  return CodeGenerator.seeder(name);
}

function generateController(name, options) {
  return CodeGenerator.controller(name, options);
}

function generatePlainController(name) {
  return CodeGenerator.controller(name, { plain: true });
}