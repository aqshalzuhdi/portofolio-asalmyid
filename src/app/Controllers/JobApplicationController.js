class JobApplicationController extends Controller {
    index(request) {
        return JobApplication.with([
            "company",
            "job_application_sections",
            "job_application_sections.job_application_section_items",
            "job_application_activities"
        ]).datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            job_identity: "required|string|unique:job_applications,job_identity",
            cv_url: "nullable|string",
            company_id: "required|int|exists:companies,id",
            position: "required|string",
            job_type: "required|string",
            location: "required|string",
            source: "required|string",
            apply_in: "required|string",
            applied_at: "required|string",
            salary: "required|num",
            notes: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var jobIdentity = String(data.job_identity || "").trim();
        var companyName = data.company_name ? String(data.company_name).trim() : "";

        if (!companyName && data.company_id) {
            var company = Company.find(data.company_id);
            if (company && company.name) {
                companyName = String(company.name).trim();
            }
        }

        var hasNodeProcess = typeof process !== "undefined" &&
            process !== null &&
            typeof process.versions === "object" &&
            Boolean(process.versions.node);

        var missingGasDocApis = typeof DriveApp === "undefined" || typeof DocumentApp === "undefined";
        var isLocalNodeRuntime = hasNodeProcess || missingGasDocApis;

        if (!isLocalNodeRuntime) {
            var generateCVPdf = CvGeneratorService.generate(jobIdentity, companyName);
            if (!generateCVPdf || !generateCVPdf.status) {
                var message = (generateCVPdf && generateCVPdf.message !== undefined)
                    ? "Generate CV PDF Error: " + generateCVPdf.message
                    : "Generate CV PDF Error: unknown error";
                return failResponse(message, 500);
            }

            if (!generateCVPdf.output) {
                return failResponse("Generate CV PDF Error: output pdf URL does not exist!", 500);
            }

            data.cv_url = generateCVPdf.output;
        }

        var result = JobApplication.create(data);
        if (!result || !result.status) {
            return result;
        }

        var insertedData = (result.data && typeof result.data === "object") ? result.data : {};
        var insertedId = insertedData.id !== undefined ? insertedData.id : null;

        if (insertedId !== null) {
            JobApplicationActivity.create({
                job_application_id: insertedId,
                activity_type: "JOB_CREATED",
                notes: "First activity",
                activity_date: new Date(),
                status: 1,
            });
        }

        return result;
    }

    show(request, id) {
        var item = JobApplication.with([
            "company",
            "job_application_sections",
            "job_application_sections.job_application_section_items",
            "job_application_activities"
        ]).find(id);
        if (!item) {
            return failResponse("Job application not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = JobApplication.find(id);
        if (!item) {
            return failResponse("Job application not found.", 404);
        }

        var data = request.except(['job_identity']);
        var validation = Validator.make(data, {
            // job_identity: "required|string",
            cv_url: "nullable|string",
            company_id: "required|int|exists:companies,id",
            position: "required|string",
            job_type: "required|string",
            location: "required|string",
            source: "required|string",
            apply_in: "required|string",
            applied_at: "required|string",
            salary: "required|num",
            notes: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = JobApplication.find(id);
        if (!item) {
            return failResponse("Job application not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const jobApplication = JobApplication.onlyTrashed().find(id);
        if (!jobApplication) {
            return failResponse("Trashed job application not found.", 404);
        }

        return JobApplication.restore(jobApplication.id);
    }

    forceDelete(request, id) {
        const jobApplication = JobApplication.withTrashed().find(id);
        if (!id || !jobApplication) {
            return failResponse("Job application not found.", 404);
        }

        return JobApplication.forceDelete(jobApplication.id);
    }
}
