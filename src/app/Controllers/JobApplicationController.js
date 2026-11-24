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

                    beforeStore: function (ctx) {
                        return this._validate(ctx, "create");
                    },

                    beforeUpdate: function (ctx) {
                        return this._validate(ctx, "update");
                    },

                    store: function (ctx) {
                        var payload = ctx.payload || {};
                        var inputData = (payload.data && typeof payload.data === "object") ? payload.data : payload;

                        var jobIdentity = inputData.job_identity || "";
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

                        ctx.payload.data.cv_url = generateCVPdf.output;
                        var result = this.superStore(ctx);
                        if (!result || !result.status) return result;

                        var insertedData = (result.data && typeof result.data === "object") ? result.data : {};
                        var insertedId = insertedData.id !== undefined ? insertedData.id : "0";

                        var jobApplicationActivity = create("job_application_activities", {
                            data: {
                              job_application_id: insertedId,
                              activity_type: "JOB_CREATED",
                              notes: "First activity",
                              activity_date: new Date(),
                              status: 1,
                            }
                        });

                        if (!jobApplicationActivity || !jobApplicationActivity.status) return jobApplicationActivity;

                        return result;
                    },

                    find: function (ctx) {
                        var id = ctx.routeParams.id || ctx.params.id;
                        var result = find(this.sheet, id, {with: this.with});

                        if(!result) return {status: false, code: 404, message: 'Data not available'};

                        return {status: true, code: 200, data: result};
                    },

                    _validate: function (ctx, mode) {
                        var payload = ctx.payload || {};
                        var data = payload.data;

                        if (!data || typeof data !== "object") {
                            return { status: false, message: "Payload data is required." };
                        }

                        var rules = mode === "create"
                            ? {
                                job_identity: "nullable|string",
                                company_id: "required|integer|exists:companies,id",
                                position: "required|string",
                                job_type: "required|string",
                                location: "required|string",
                                source: "required|string",
                                apply_in: "required|string",
                                applied_at: "required",
                                salary: "nullable|numeric",
                                notes: "nullable|string",
                            }
                            : {
                                id: "required|exists:job_applications,id",
                                job_identity: "nullable|string",
                                company_id: "required|integer|exists:companies,id",
                                position: "required|string",
                                job_type: "required|string",
                                location: "required|string",
                                source: "required|string",
                                apply_in: "required|string",
                                applied_at: "required",
                                salary: "nullable|numeric",
                                notes: "nullable|string",
                            };

                        var validation = Validator.make(data, rules);
                        if (validation.fails()) {
                            return {
                                status: false,
                                code: 422,
                                message: validation.firstError(),
                                errors: validation.errors()
                            };
                        }

                        return { status: true };
                    }
                });
            }
            var val = _instance[prop];
            return typeof val === "function" ? val.bind(_instance) : val;
        }
    });
})();
