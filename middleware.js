function middlewareAuth(request_object, is_post = false) {
  var providedKey = null;

  if(is_post && request_object.postData && request_object.postData.type === "application/json") {
    try {
      var payload = JSON.parse(request_object.postData.contents);
      if(payload.session) providedKey = payload.session;
    }catch(e) {

    }
  }

  if(!providedKey && request_object && request_object.parameter && request_object.parameter.session) {
    providedKey = request_object.parameter.session;
  }

  if(!providedKey) {
    return {status: false, message: "Unauthorized2."};
  }

  var getSheet = sheet().getSheetByName("users");
  if(!getSheet) return {status: false, message: "Internal error, users table not  found."};

  var rows = getSheet.getDataRange().getValues();
  if(rows.length < 2) return {status: false, message: "Unauthorized3."};

  var headers = rows[0];
  var sessionIndex = headers.indexOf('session');

  if(sessionIndex === -1) {
    return {status: false, message: "Internal error, column session not found!"};
  }

  for(var i = 1; i < rows.length; i++) {
    var cellValue = rows[i][sessionIndex] != null ? rows[i][sessionIndex].toString().trim() : "";
    var keyValue = providedKey != null ? providedKey.toString().trim() : "";
    
    if(cellValue === keyValue && cellValue !== "") {
      var data = {};
      for (var j = 0; j < headers.length; j++) {
          var headerKey = headers[j] ? headers[j].toString().trim() : `col_${j}`;
          data[headerKey] = rows[i][j] !== undefined ? rows[i][j] : "";
      }

      return {status: true, message: "Authorized", data: data};
    }
  }

  return {status: false, message: "Unauthorized4."};
}