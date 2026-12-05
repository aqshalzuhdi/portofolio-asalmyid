class WorkExperienceController extends Controller {
    index(request) {
        return WorkExperience.with(["company", "work_experience_details"]).datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            company_id: "required|int|exists:companies,id",
            position: "required|string|max:255",
            employment_type: "required|string",
            location: "required|string",
            start_date: "required|string",
            end_date: "required|string",
            is_current: "required|int",
            description: "nullable|string",
        }, {
            "company_id.exists": "The selected company is invalid."
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return WorkExperience.create(data);
    }

    show(request, id) {
        var item = WorkExperience.with(["company", "work_experience_details"]).find(id);
        if (!item) {
            return failResponse("Work experience not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = WorkExperience.find(id);
        if (!item) {
            return failResponse("Work experience not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            company_id: "required|int|exists:companies,id",
            position: "required|string|max:255",
            employment_type: "required|string",
            location: "required|string",
            start_date: "required|string",
            end_date: "required|string",
            is_current: "required|int",
            description: "nullable|string",
        }, {
            "company_id.exists": "The selected company is invalid."
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = WorkExperience.find(id);
        if (!item) {
            return failResponse("Work experience not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const workExperience = WorkExperience.onlyTrashed().find(id);
        if (!workExperience) {
            return failResponse("Trashed work experience not found.", 404);
        }

        return WorkExperience.restore(workExperience.id);
    }

    forceDelete(request, id) {
        const workExperience = WorkExperience.withTrashed().find(id);
        if (!id || !workExperience) {
            return failResponse("Work experience not found.", 404);
        }

        return WorkExperience.forceDelete(workExperience.id);
    }
}
