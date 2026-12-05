class JobApplicationActivityLocationController extends Controller {
    index(request) {
        return JobApplicationActivityLocation.datatable(request);
    }

    store(request) {
        return failResponse("JobApplicationActivityLocation does not support the store method.", 405);
    }

    show(request, id) {
        var item = JobApplicationActivityLocation.with([
            "job_application_activity.job_application.company"
        ]).find(id);
        if (!item) {
            return failResponse("Job application activity location not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    detail(request, id) {
        var data = request.only(["job_application_activity_id", "ip_address"]);
        var validation = Validator.make(data, {
            job_application_activity_id: "required|int|exists:job_application_activities,id",
            ip_address: "required|string|exists:job_application_activity_locations,ip_address",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var item = JobApplicationActivityLocation.with([
                "job_application_activity.job_application.company"
            ])
            .where("job_application_activity_id", data.job_application_activity_id)
            .where("ip_address", data.ip_address)
            .first();
        if (!item) {
            return failResponse("Job application activity location not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        return failResponse("JobApplicationActivityLocation does not support the update method.", 405);
    }

    destroy(request, id) {
        return failResponse("JobApplicationActivityLocation does not support the destroy method.", 405);
    }
}
