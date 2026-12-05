class EducationController extends Controller {
    index(request) {
        return Education.datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            institution: "required|string|max:255",
            degree: "required|string|max:255",
            major: "nullable|string|max:255",
            location: "required|string|max:255",
            start_date: "required|string|max:50",
            end_date: "required|string|max:50",
            gpa: "required|num|max:50",
            description: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return Education.create(data);
    }

    show(request, id) {
        var item = Education.find(id);
        if (!item) {
            return failResponse("Education not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = Education.find(id);
        if (!item) {
            return failResponse("Education not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            institution: "required|string|max:255",
            degree: "required|string|max:255",
            major: "nullable|string|max:255",
            location: "required|string|max:255",
            start_date: "required|string|max:50",
            end_date: "required|string|max:50",
            gpa: "required|num|max:50",
            description: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = Education.find(id);
        if (!item) {
            return failResponse("Education not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const education = Education.onlyTrashed().find(id);
        if (!education) {
            return failResponse("Trashed education not found.", 404);
        }

        return Education.restore(education.id);
    }

    forceDelete(request, id) {
        const education = Education.withTrashed().find(id);
        if (!id || !education) {
            return failResponse("Education not found.", 404);
        }

        return Education.forceDelete(education.id);
    }
}
