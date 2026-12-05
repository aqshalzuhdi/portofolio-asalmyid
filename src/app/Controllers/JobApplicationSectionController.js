class JobApplicationSectionController extends Controller {
    index(request) {
        return JobApplicationSection.with([
            "job_application.company",
            "job_application_section_items",
        ]).datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            job_application_id: "required|int|exists:job_applications,id",
            section_type: "required|string|max:255",
            title: "required|string",
            visibility: "required|int",
            display_order: "required|int",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return JobApplicationSection.create(data);
    }

    show(request, id) {
        var item = JobApplicationSection.with([
            "job_application.company",
            "job_application_section_items",
        ]).find(id);
        if (!item) {
            return failResponse("Job application section not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = JobApplicationSection.find(id);
        if (!item) {
            return failResponse("Job application section not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            job_application_id: "required|int|exists:job_applications,id",
            section_type: "required|string|max:255",
            title: "required|string",
            visibility: "required|int",
            display_order: "required|int",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = JobApplicationSection.find(id);
        if (!item) {
            return failResponse("Job application section not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const jobApplicationSection = JobApplicationSection.onlyTrashed().find(id);
        if (!jobApplicationSection) {
            return failResponse("Trashed job application section not found.", 404);
        }

        return JobApplicationSection.restore(jobApplicationSection.id);
    }

    forceDelete(request, id) {
        const jobApplicationSection = JobApplicationSection.withTrashed().find(id);
        if (!id || !jobApplicationSection) {
            return failResponse("Job application section not found.", 404);
        }

        return JobApplicationSection.forceDelete(jobApplicationSection.id);
    }
}
