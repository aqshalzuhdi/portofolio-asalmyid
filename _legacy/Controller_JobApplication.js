var JobApplicationController = BaseController.init({
  sheet: "job_applications",
  with: [
    "company",
    "job_application_sections",
    "job_application_sections.job_application_section_items",
    "job_application_activities"
  ],

  store: function (ctx) {
    var result = this.superStore(ctx);
    if (!result.status) return result;

    var payload = ctx.payload;
    var jobIdentity = payload.data.job_identity;
    var companyName = (payload.data && payload.data.company_name) ? payload.data.company_name : "";

    var generateCVPdf = processJobApplicationCV(jobIdentity, companyName);
    if (!generateCVPdf.status) {
      var message = (generateCVPdf.message !== undefined)
        ? "Generate CV PDF Error: " + generateCVPdf.message
        : "";
      return { status: false, message: message };
    }

    if (generateCVPdf.output === undefined || generateCVPdf.output === "") {
      return { status: false, message: "Generate CV PDF Error: output pdf URL is not exists!" };
    }

    var cvURL = generateCVPdf.output;
    var insertedId = (result.data && result.data.id) ? result.data.id : "0";
    var execUpdate = update("job_applications", { data: { id: insertedId, cv_url: cvURL } });

    if (!execUpdate.status) return execUpdate;

    result.data.cv_url = cvURL;
    return result;
  }
});