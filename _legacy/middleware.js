/**
 * ============================================================================
 * AUTHENTICATION MIDDLEWARE (Real-Time Session Verification)
 * ============================================================================
 */
function extractSessionToken(requestObject, isPost) {
  if (!requestObject) return null;

  if (isPost && requestObject.postData && requestObject.postData.contents) {
    try {
      var payload = JSON.parse(requestObject.postData.contents);
      if (payload && payload.session) {
        return String(payload.session).trim();
      }
    } catch (e) {}
  }

  if (requestObject.parameter && requestObject.parameter.session) {
    return String(requestObject.parameter.session).trim();
  }

  return null;
}

function middlewareAuth(requestObject, isPost) {
  var providedKey = extractSessionToken(requestObject, Boolean(isPost));
  if (!providedKey) {
    return { status: false, code: 401, message: "Unauthorized" };
  }

  // Baca langsung dari Spreadsheet (bypass cache) agar status sesi selalu real-time
  var rows = sheetRows("users");
  if (!rows || rows.length < 2) {
    return { status: false, code: 401, message: "Unauthorized" };
  }

  var headers = rows[0].map(function (h, idx) {
    return h !== null && h !== undefined && String(h).trim() !== ""
      ? String(h).trim()
      : "col_" + idx;
  });

  var sessionIndex = headers.indexOf("session");
  if (sessionIndex === -1) {
    return { status: false, code: 500, message: "Internal error: column 'session' not found." };
  }

  var deletedAtIndex = headers.indexOf("deleted_at");

  for (var i = 1; i < rows.length; i++) {
    var row = rows[i];
    var cellSession = row[sessionIndex] !== null && row[sessionIndex] !== undefined
      ? String(row[sessionIndex]).trim()
      : "";

    if (cellSession !== "" && cellSession === providedKey) {
      // Tolak jika akun sudah di-soft delete
      if (
        deletedAtIndex !== -1 &&
        row[deletedAtIndex] !== "" &&
        row[deletedAtIndex] !== null &&
        row[deletedAtIndex] !== undefined
      ) {
        return { status: false, code: 401, message: "Unauthorized" };
      }

      var userData = {};
      for (var j = 0; j < headers.length; j++) {
        var key = headers[j];
        if (key === "password") continue; // Jangan pernah sertakan hash password ke context
        userData[key] = row[j] !== undefined ? row[j] : "";
      }

      return {
        status: true,
        message: "Authorized",
        data: userData
      };
    }
  }

  return { status: false, code: 401, message: "Unauthorized" };
}