/**
 * ============================================================================
 * DEVELOPER & MAINTENANCE TOOLS (Jalankan Manual dari Editor GAS)
 * ============================================================================
 */
var DevTools = {
  authorizeDocsScope: function () {
    var files = DriveApp.getFilesByType(MimeType.GOOGLE_DOCS);
    if (files.hasNext()) {
      var doc = DocumentApp.openById(files.next().getId());
      Logger.log("Otorisasi Docs berhasil: " + doc.getName());
    }
  },

  testAuthHashFlow: function (username, plainPassword) {
    var testUser = username || "admin";
    var testPass = plainPassword || "admin";

    var freshHash = Hash.make(testPass);
    Logger.log("1. Test Memori (Harus true): " + Hash.check(testPass, freshHash));

    var result = read("users", { username: testUser, with_password: true, with: "none" });
    if (!result.status || !result.data || result.data.length === 0) {
      Logger.log("STOP: User '" + testUser + "' tidak ditemukan.");
      return;
    }

    var user = result.data[0];
    var parts = String(user.password || "").split("$");
    Logger.log("2. Jumlah segmen hash (Harus 5): " + parts.length);
    Logger.log("3. Hasil Hash.check(sheet): " + Hash.check(testPass, user.password));
  }
};

function forceDocAccess() {
  DevTools.authorizeDocsScope();
}

function doLogin() {
  DevTools.testAuthHashFlow("admin", "admin");
}