/**
 * ============================================================================
 * CV GENERATOR SERVICE (Google Docs Template -> PDF Export)
 * ============================================================================
 */

var CvGeneratorService = {
    DOCS_SYNC_DELAY_MS: 2000,
    URL_PLACEHOLDER: "{{URL_PORTO}}",

    generate: function (identityGenerate, companyName) {
        try {
            var templateFile = DriveApp.getFileById(CONFIG.DOC_CV_ID);
            var targetFolder = DriveApp.getFolderById(CONFIG.DRIVE_FOLDER_ID);
            var baseURL = CONFIG.BASE_URL;

            var tempFile = templateFile.makeCopy("CV_" + identityGenerate, targetFolder);
            Utilities.sleep(this.DOCS_SYNC_DELAY_MS);

            var doc = DocumentApp.openById(tempFile.getId());
            var body = doc.getBody();
            var targetUrl = baseURL + "?i=" + identityGenerate;

            body.replaceText(this.URL_PLACEHOLDER, baseURL);
            this._attachHyperlinkToContainer(body, baseURL, targetUrl);
            doc.saveAndClose();

            var sanitizedCompany = this._formatCompanyPrefix(companyName);
            var pdfBlob = tempFile.getAs("application/pdf");
            pdfBlob.setName("CV_" + sanitizedCompany + identityGenerate + ".pdf");

            var pdfFile = targetFolder.createFile(pdfBlob);
            tempFile.setTrashed(true);

            return { status: true, output: pdfFile.getUrl() };
        } catch (error) {
            Logger.log("CvGeneratorService Error: " + error.toString());
            return { status: false, message: error.message };
        }
    },

    _formatCompanyPrefix: function (companyName) {
        var clean = String(companyName || "")
            .replace(/[^a-zA-Z0-9\s]/g, "")
            .trim()
            .replace(/\s+/g, "-")
            .toUpperCase();

        return clean ? clean + "-" : "";
    },

    _attachHyperlinkToContainer: function (container, searchText, targetUrl) {
        var numChildren = container.getNumChildren();
        for (var i = 0; i < numChildren; i++) {
            var child = container.getChild(i);
            var type = child.getType();

            if (type === DocumentApp.ElementType.PARAGRAPH) {
                this._applyLinkToElement(child.asParagraph(), searchText, targetUrl);
            } else if (type === DocumentApp.ElementType.LIST_ITEM) {
                this._applyLinkToElement(child.asListItem(), searchText, targetUrl);
            } else if (type === DocumentApp.ElementType.TABLE) {
                var table = child.asTable();
                for (var r = 0; r < table.getNumRows(); r++) {
                    var row = table.getRow(r);
                    for (var c = 0; c < row.getNumCells(); c++) {
                        this._attachHyperlinkToContainer(row.getCell(c), searchText, targetUrl);
                    }
                }
            }
        }
    },

    _applyLinkToElement: function (element, searchText, targetUrl) {
        var textObj = element.editAsText();
        var textString = textObj.getText();
        var index = textString.indexOf(searchText);

        while (index !== -1) {
            textObj.setLinkUrl(index, index + searchText.length - 1, targetUrl);
            index = textString.indexOf(searchText, index + searchText.length);
        }
    }
};

function processJobApplicationCV(identityGenerate, companyName) {
    return CvGeneratorService.generate(identityGenerate, companyName);
}
