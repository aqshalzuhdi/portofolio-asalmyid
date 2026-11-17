/**
 * Fungsi untuk memproses CV, mengganti link website, export ke PDF, dan simpan ke Spreadsheet.
 * 
 * @param {string} identityGenerate - Nilai unik identity untuk link baru.
 * @param {string} companyName - Nama perusahaan tujuan.
 */
function processJobApplicationCV(identityGenerate, companyName) {
  /* 
   * Catatan Troubleshooting untuk docId:
   * Mengatasi error "Conversion from application/vnd.openxmlformats-officedocument... to application/pdf failed".
   * 
   * Solusi:
   * 1. Pastikan template CV di Google Drive berformat Google Docs asli, bukan file .docx (Microsoft Word).
   * 2. Cara mengubahnya: Buka file template di Google Drive, lalu pilih menu File > "Simpan sebagai Google Dokumen" (Save as Google Docs).
   * 3. Ambil ID dari file Google Docs yang baru tersebut, lalu perbarui variabel `docId` di dalam kode.
   * 4. Dengan format Google Docs asli, fungsi `tempFile.getAs("application/pdf")` akan berjalan lancar tanpa kendala konversi.
   */

  try {
    var docId = CONFIG.DOC_CV_ID;
    var folderId = CONFIG.DRIVE_FOLDER_ID;

    const baseURL = CONFIG.BASE_URL;

    var templateFile = DriveApp.getFileById(docId);
    var targetFolder = DriveApp.getFolderById(folderId);
    var tempFile = templateFile.makeCopy("CV_" + identityGenerate, targetFolder);
    var tempDocId = tempFile.getId();

    Utilities.sleep(2000);

    var doc = DocumentApp.openById(tempDocId);
    var body = doc.getBody();

    var targetUrl = baseURL + "?i=" + identityGenerate;

    // Ganti placeholder "{{URL_PORTO}}" dengan teks bersih "https://asal.my.id"
    body.replaceText("{{URL_PORTO}}", baseURL);

    // Sematkan link aktif (targetUrl) pada teks "https://asal.my.id" tersebut
    setLinkToMatchingText(body, baseURL, targetUrl);

    doc.saveAndClose();

    companyName = (companyName || '')
        .replace(/[^a-zA-Z0-9\s]/g, '')
        .trim()
        .replace(/\s+/g, '-')
        .toUpperCase();
    companyName = companyName ? companyName + '-' : '';

    var pdfBlob = tempFile.getAs("application/pdf");
    pdfBlob.setName("CV_" + companyName + identityGenerate + ".pdf");

    var pdfFile = targetFolder.createFile(pdfBlob);
    var pdfUrl = pdfFile.getUrl();

    // Hapus file Google Docs sementara, sisakan PDF-nya
    tempFile.setTrashed(true);

    return { status: true, output: pdfUrl };
  } catch (error) {
    Logger.log("Terjadi kesalahan: " + error.toString());
    return { status: false, message: error.message };
  }
}

/**
 * Helper function untuk menyematkan hyperlink aktif pada teks tertentu di Google Docs
 */
function setLinkToMatchingText(container, searchText, targetUrl) {
  var numChildren = container.getNumChildren();
  for (var i = 0; i < numChildren; i++) {
    var child = container.getChild(i);
    var type = child.getType();

    if (type === DocumentApp.ElementType.PARAGRAPH) {
      applyLinkToText(child.asParagraph(), searchText, targetUrl);
    } else if (type === DocumentApp.ElementType.LIST_ITEM) {
      applyLinkToText(child.asListItem(), searchText, targetUrl);
    } else if (type === DocumentApp.ElementType.TABLE) {
      var table = child.asTable();
      for (var r = 0; r < table.getNumRows(); r++) {
        var row = table.getRow(r);
        for (var c = 0; c < row.getNumCells(); c++) {
          setLinkToMatchingText(row.getCell(c), searchText, targetUrl);
        }
      }
    }
  }
}

function applyLinkToText(element, searchText, targetUrl) {
  var textObj = element.editAsText();
  var textString = textObj.getText();
  var index = textString.indexOf(searchText);

  while (index !== -1) {
    textObj.setLinkUrl(index, index + searchText.length - 1, targetUrl);
    index = textString.indexOf(searchText, index + searchText.length);
  }
}