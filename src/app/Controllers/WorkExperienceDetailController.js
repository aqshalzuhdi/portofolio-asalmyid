class WorkExperienceDetailController extends Controller {
    index(request) {
        return WorkExperienceDetail.with(["work_experience", "work_experience.company"]).datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            work_experience_id: "required|int|exists:work_experiences,id",
            content: "required|string",
            display_order: "nullable|int",
            visibility: "required|int"
        }, {
            "work_experience_id.exists": "The selected work experience is invalid."
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return WorkExperienceDetail.create(data);
    }

    show(request, id) {
        var item = WorkExperienceDetail.with(["work_experience", "work_experience.company"]).find(id);
        if (!item) {
            return failResponse("Work experience detail not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = WorkExperienceDetail.find(id);
        if (!item) {
            return failResponse("Work experience detail not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            work_experience_id: "required|int|exists:work_experiences,id",
            content: "required|string",
            display_order: "nullable|int",
            visibility: "required|int"
        }, {
            "work_experience_id.exists": "The selected work experience is invalid."
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = WorkExperienceDetail.find(id);
        if (!item) {
            return failResponse("Work experience detail not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const workExperienceDetail = WorkExperienceDetail.onlyTrashed().find(id);
        if (!workExperienceDetail) {
            return failResponse("Trashed work experience detail not found.", 404);
        }

        return WorkExperienceDetail.restore(workExperienceDetail.id);
    }

    forceDelete(request, id) {
        const workExperienceDetail = WorkExperienceDetail.withTrashed().find(id);
        if (!id || !workExperienceDetail) {
            return failResponse("Work experience detail not found.", 404);
        }

        return WorkExperienceDetail.forceDelete(workExperienceDetail.id);
    }
}
