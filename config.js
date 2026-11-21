/**
 * ============================================================================
 * APPLICATION CONFIGURATION & WORKSPACE AUTO-PROVISIONING
 * ============================================================================
 */
const CONFIG = {
  _runtime: {},

  has: function (key) {
    if (this._runtime[key]) return true;
    const value = PropertiesService.getScriptProperties().getProperty(key);
    return value !== null && String(value).trim() !== "";
  },

  get: function (key) {
    if (this._runtime[key]) {
      return this._runtime[key];
    }

    const value = PropertiesService.getScriptProperties().getProperty(key);
    if (!value || String(value).trim() === "") {
      throw new Error("Missing required configuration: " + key + ". Jalankan setupWorkspace() terlebih dahulu.");
    }
    return String(value).trim();
  },

  getOptional: function (key, defaultValue) {
    if (this._runtime[key]) {
      return this._runtime[key];
    }
    const value = PropertiesService.getScriptProperties().getProperty(key);
    return value !== null && String(value).trim() !== "" ? String(value).trim() : defaultValue;
  },

  get SHEET_ID() {
    return this.get("SHEET_ID");
  },

  get DOC_CV_ID() {
    return this.get("DOC_CV_ID");
  },

  get DRIVE_FOLDER_ID() {
    return this.get("DRIVE_FOLDER_ID");
  },

  get BASE_URL() {
    return this.get("BASE_URL");
  }
};

var WorkspaceSetup = {
  DEFAULT_SPREADSHEET_NAME: "Database Portofolio - Asal.My.ID",
  DEFAULT_FOLDER_NAME: "Asal.My.ID - Generated CVs",
  DEFAULT_CV_DOC_NAME: "Template_CV_AsalMyID",
  DEFAULT_BASE_URL: "https://asal.my.id",

  /**
   * Memeriksa Script Properties; membuat resource Google yang belum tersedia
   * dan menampilkan ringkasan Key-Value di Logger.log()
   */
  init: function () {
    var report = [];
    var hasNewlyCreated = false;

    // 1. SHEET_ID (Google Spreadsheet)
    var sheetId = "";
    var sheetUrl = "";
    if (CONFIG.has("SHEET_ID")) {
      sheetId = CONFIG.get("SHEET_ID");
      sheetUrl = "https://docs.google.com/spreadsheets/d/" + sheetId;
      report.push({ key: "SHEET_ID", value: sheetId, status: "EXISTING", url: sheetUrl });
    } else {
      var newSs = SpreadsheetApp.create(this.DEFAULT_SPREADSHEET_NAME);
      sheetId = newSs.getId();
      sheetUrl = newSs.getUrl();
      CONFIG._runtime.SHEET_ID = sheetId;
      hasNewlyCreated = true;
      report.push({ key: "SHEET_ID", value: sheetId, status: "CREATED", url: sheetUrl });
    }

    // 2. DRIVE_FOLDER_ID (Google Drive Folder)
    var folderId = "";
    var folderUrl = "";
    var targetFolder = null;
    if (CONFIG.has("DRIVE_FOLDER_ID")) {
      folderId = CONFIG.get("DRIVE_FOLDER_ID");
      targetFolder = DriveApp.getFolderById(folderId);
      folderUrl = targetFolder.getUrl();
      report.push({ key: "DRIVE_FOLDER_ID", value: folderId, status: "EXISTING", url: folderUrl });
    } else {
      targetFolder = DriveApp.createFolder(this.DEFAULT_FOLDER_NAME);
      folderId = targetFolder.getId();
      folderUrl = targetFolder.getUrl();
      CONFIG._runtime.DRIVE_FOLDER_ID = folderId;
      hasNewlyCreated = true;
      report.push({ key: "DRIVE_FOLDER_ID", value: folderId, status: "CREATED", url: folderUrl });
    }

    // 3. DOC_CV_ID (Google Docs Template CV dengan placeholder {{URL_PORTO}})
    var docId = "";
    var docUrl = "";
    if (CONFIG.has("DOC_CV_ID")) {
      docId = CONFIG.get("DOC_CV_ID");
      docUrl = "https://docs.google.com/document/d/" + docId;
      report.push({ key: "DOC_CV_ID", value: docId, status: "EXISTING", url: docUrl });
    } else {
      var newDoc = DocumentApp.create(this.DEFAULT_CV_DOC_NAME);
      var body = newDoc.getBody();
      body.appendParagraph("CURRICULUM VITAE").setHeading(DocumentApp.ParagraphHeading.HEADING1);
      body.appendParagraph("Portfolio & Live Tracking Link: {{URL_PORTO}}");
      body.appendParagraph("");
      body.appendParagraph("Silakan sesuaikan layout CV ini. Teks {{URL_PORTO}} akan otomatis diganti menjadi link tracking unik setiap kali lamaran dibuat.");
      newDoc.saveAndClose();

      docId = newDoc.getId();
      docUrl = newDoc.getUrl();

      // Pindahkan template Doc ke dalam folder Drive yang telah disiapkan
      DriveApp.getFileById(docId).moveTo(targetFolder);

      CONFIG._runtime.DOC_CV_ID = docId;
      hasNewlyCreated = true;
      report.push({ key: "DOC_CV_ID", value: docId, status: "CREATED", url: docUrl });
    }

    // 4. BASE_URL
    var baseUrl = "";
    if (CONFIG.has("BASE_URL")) {
      baseUrl = CONFIG.get("BASE_URL");
      report.push({ key: "BASE_URL", value: baseUrl, status: "EXISTING", url: baseUrl });
    } else {
      baseUrl = this.DEFAULT_BASE_URL;
      CONFIG._runtime.BASE_URL = baseUrl;
      hasNewlyCreated = true;
      report.push({ key: "BASE_URL", value: baseUrl, status: "DEFAULT", url: baseUrl });
    }

    this._printReport(report, hasNewlyCreated);
    return { status: true, created: hasNewlyCreated, properties: report };
  },

  _printReport: function (report, hasNewlyCreated) {
    Logger.log("====================================================================");
    Logger.log(" WORKSPACE ENVIRONMENT & SCRIPT PROPERTIES REPORT");
    Logger.log("====================================================================");

    report.forEach(function (item) {
      Logger.log("[" + item.status + "] " + item.key + " = " + item.value);
      Logger.log("           URL: " + item.url);
    });

    if (hasNewlyCreated) {
      Logger.log("--------------------------------------------------------------------");
      Logger.log(" SALIN KEY & VALUE DI BAWAH KE: Project Settings > Script Properties");
      Logger.log("--------------------------------------------------------------------");
      report.forEach(function (item) {
        if (item.status !== "EXISTING") {
          Logger.log(item.key + " : " + item.value);
        }
      });
    } else {
      Logger.log("Semua Script Properties sudah terkonfigurasi.");
    }
    Logger.log("====================================================================");
  }
};

/**
 * Jalankan manual dari toolbar Web Editor GAS untuk inisialisasi awal environment
 */
function setupWorkspace() {
  return WorkspaceSetup.init();
}