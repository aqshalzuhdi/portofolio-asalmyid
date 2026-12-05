class CompanyController extends Controller {
    index(request) {
        return Company.datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            logo: "required|string",
            name: "required|string|max:255",
            email: "nullable|email",
            phone: "nullable",
            website: "nullable|string",
            industry: "required|string",
            address: "nullable|string",
            description: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return Company.create(data);
    }

    show(request, id) {
        var item = Company.find(id);
        if (!item) {
            return failResponse("Company not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = Company.find(id);
        if (!item) {
            return failResponse("Company not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            logo: "required|string",
            name: "required|string|max:255",
            email: "nullable|email",
            phone: "nullable",
            website: "nullable|string",
            industry: "required|string",
            address: "nullable|string",
            description: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = Company.find(id);
        if (!item) {
            return failResponse("Company not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const company = Company.onlyTrashed().find(id);
        if (!company) {
            return failResponse("Trashed company not found.", 404);
        }

        return Company.restore(company.id);
    }

    forceDelete(request, id) {
        const company = Company.withTrashed().find(id);
        if (!id || !company) {
            return failResponse("Company not found.", 404);
        }

        return Company.forceDelete(company.id);
    }
}
