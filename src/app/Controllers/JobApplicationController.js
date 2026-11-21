var JobApplicationController = (function () {
    var _instance;
    return new Proxy({}, {
        get: function (_, prop) {
            if (!_instance) {
                _instance = BaseController.init({
                    sheet: "job_applications",
                    with: [
                        "company",
                        "job_application_sections",
                        "job_application_sections.job_application_section_items",
                        "job_application_activities"
                    ],

                    store: function (ctx) {
                        var result = this.superStore(ctx);
                        if (!result || !result.status) return result;

                        var payload = ctx.payload || {};
                        var inputData = (payload.data && typeof payload.data === "object") ? payload.data : payload;
                        var insertedData = (result.data && typeof result.data === "object") ? result.data : {};

                        var jobIdentity = inputData.job_identity || insertedData.job_identity || "";
                        var companyName = inputData.company_name || "";

                        var generateCVPdf = CvGeneratorService.generate(jobIdentity, companyName);
                        if (!generateCVPdf || !generateCVPdf.status) {
                            var message = (generateCVPdf && generateCVPdf.message !== undefined)
                                ? "Generate CV PDF Error: " + generateCVPdf.message
                                : "Generate CV PDF Error: unknown error";
                            return { status: false, message: message };
                        }

                        if (!generateCVPdf.output) {
                            return { status: false, message: "Generate CV PDF Error: output pdf URL is not exists!" };
                        }

                        var cvURL = generateCVPdf.output;
                        var insertedId = insertedData.id !== undefined ? insertedData.id : "0";
                        var execUpdate = update("job_applications", {
                            data: { id: insertedId, cv_url: cvURL }
                        });

                        if (!execUpdate || !execUpdate.status) return execUpdate;

                        result.data.cv_url = cvURL;
                        return result;
                    }
                });
            }
            var val = _instance[prop];
            return typeof val === "function" ? val.bind(_instance) : val;
        }
    });
})();
