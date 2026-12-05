class SkillController extends Controller {
    index(request) {
        return Skill.datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            category: "required|string",
            name: "required|string|max:255",
            image: "required|string",
            description: "nullable|string",
            is_active: "required|int"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return Skill.create(data);
    }

    show(request, id) {
        var item = Skill.find(id);
        if (!item) {
            return failResponse("Skill not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = Skill.find(id);
        if (!item) {
            return failResponse("Skill not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            category: "required|string",
            name: "required|string|max:255",
            image: "required|string",
            description: "nullable|string",
            is_active: "required|int"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = Skill.find(id);
        if (!item) {
            return failResponse("Skill not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const skill = Skill.onlyTrashed().find(id);
        if (!skill) {
            return failResponse("Trashed skill not found.", 404);
        }

        return Skill.restore(skill.id);
    }

    forceDelete(request, id) {
        const skill = Skill.withTrashed().find(id);
        if (!id || !skill) {
            return failResponse("Skill not found.", 404);
        }

        return Skill.forceDelete(skill.id);
    }
}
