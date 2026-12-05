class JobApplicationSectionItemController extends Controller {
    index(request) {
        return JobApplicationSectionItem.with([
            "job_application_section.job_application.company"
        ]).datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            job_application_section_id: "required|int|exists:job_application_sections,id",
            item_type: "required|string",
            content: "required|string",
            display_order: "required|int",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return JobApplicationSectionItem.create(data);
    }

    show(request, id) {
        var item = JobApplicationSectionItem.with([
            "job_application_section.job_application.company"
        ]).find(id);
        if (!item) {
            return failResponse("Job application section item not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = JobApplicationSectionItem.find(id);
        if (!item) {
            return failResponse("Job application section item not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            job_application_section_id: "required|int|exists:job_application_sections,id",
            item_type: "required|string",
            content: "required|string",
            display_order: "required|int",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = JobApplicationSectionItem.find(id);
        if (!item) {
            return failResponse("Job application section item not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const jobApplicationSectionItem = JobApplicationSectionItem.onlyTrashed().find(id);
        if (!jobApplicationSectionItem) {
            return failResponse("Trashed job application section item not found.", 404);
        }

        return JobApplicationSectionItem.restore(jobApplicationSectionItem.id);
    }

    forceDelete(request, id) {
        const jobApplicationSectionItem = JobApplicationSectionItem.withTrashed().find(id);
        if (!id || !jobApplicationSectionItem) {
            return failResponse("Job application section item not found.", 404);
        }

        return JobApplicationSectionItem.forceDelete(jobApplicationSectionItem.id);
    }
}
