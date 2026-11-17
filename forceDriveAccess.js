function forceDocAccess() {
  // Dummy call untuk memicu izin Google Docs
  var files = DriveApp.getFilesByType(MimeType.GOOGLE_DOCS);
  if (files.hasNext()) {
    var docId = files.next().getId();
    var doc = DocumentApp.openById(docId);
    Logger.log("Berhasil membuka dokumen: " + doc.getName());
  }
}