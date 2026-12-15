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
            if (typeof DriveApp === "undefined" || typeof DocumentApp === "undefined") {
                return {
                    status: false,
                    message: "DriveApp/DocumentApp is only available in Google Apps Script runtime."
                };
            }

            var props = PropertiesService.getScriptProperties();
            var docCvId = String(CONFIG.DOC_CV_ID || props.getProperty("DOC_CV_ID") || "").trim();
            var driveFolderId = String(CONFIG.DRIVE_FOLDER_ID || props.getProperty("DRIVE_FOLDER_ID") || "").trim();
            var baseURL = String(CONFIG.BASE_URL || props.getProperty("BASE_URL") || "").trim();

            if (!docCvId) {
                return { status: false, message: "Script Property 'DOC_CV_ID' is missing or empty." };
            }
            if (!driveFolderId) {
                return { status: false, message: "Script Property 'DRIVE_FOLDER_ID' is missing or empty." };
            }
            if (!baseURL) {
                return { status: false, message: "Script Property 'BASE_URL' is missing or empty." };
            }
            if (!identityGenerate) {
                return { status: false, message: "job_identity is required to generate CV PDF." };
            }

            var templateFile = DriveApp.getFileById(docCvId);
            var targetFolder = DriveApp.getFolderById(driveFolderId);

            var tempFile = templateFile.makeCopy("CV_" + identityGenerate, targetFolder);
            Utilities.sleep(this.DOCS_SYNC_DELAY_MS);

            var doc = DocumentApp.openById(tempFile.getId());
            var body = doc.getBody();
            var targetUrl = baseURL + "?i=" + identityGenerate;

            body.replaceText(this.URL_PLACEHOLDER, baseURL);
            this._attachHyperlinkToContainer(body, baseURL, targetUrl);
            doc.saveAndClose();

            var sanitizedCompany = this._formatCompanyPrefix(companyName);
            var pdfFileName = "CV_" + sanitizedCompany + identityGenerate + ".pdf";
            var pdfBlob = tempFile.getAs("application/pdf");
            pdfBlob.setName(pdfFileName);

            var pdfFile = targetFolder.createFile(pdfBlob);
            tempFile.setTrashed(true);

            return {
                status: true,
                output: pdfFile.getUrl(),
                fileName: pdfFileName,
                mimeType: "application/pdf"
            };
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
