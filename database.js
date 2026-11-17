// const SHEET_ID = CONFIG.SHEET_ID;

function sheet() {
  return SpreadsheetApp.openById(CONFIG.SHEET_ID);
}

function sheetRows(name) {
  var getSheet = sheet().getSheetByName(name);
  return getSheet.getDataRange().getValues();
}