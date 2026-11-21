var JobApplicationActivityController = (function () {
    var _instance;
    return new Proxy({}, {
        get: function (_, prop) {
            if (!_instance) {
                _instance = BaseController.init({
                    sheet: "job_application_activities",
                    with: [],

                    // Optional lifecycle hooks (beforeStore, afterStore, beforeUpdate, afterUpdate, beforeDestroy, afterDestroy):
                    // beforeStore: function (ctx) {
                    //     return { status: true };
                    // },
                    //
                    // Or override resource methods (index, store, update, destroy, restore, forceDelete):
                    // store: function (ctx) {
                    //     return this.superStore(ctx);
                    // }

                    hrView: function (ctx) {
                        var payload = ctx.payload;
                        if (payload.data === undefined) {
                            return { status: false, message: "Payload must be filled!" };
                        }

                        var data = payload.data;
                        var jobIdentity = (data.job_identity !== undefined && data.job_identity !== null && data.job_identity !== "")
                            ? data.job_identity
                            : "Y7V5";

                        var jobApplication = read("job_applications", {
                            job_identity: jobIdentity.toString().toUpperCase(),
                            with: "none"
                        });

                        if (!jobApplication.status) {
                            return {status: false, message: `Job Application #${String(jobIdentity).toUpperCase()} not available!`};
                        }

                        var jobApplicationId = (jobApplication.data[0] && jobApplication.data[0]?.id) ? jobApplication.data[0]?.id : "";
                        if (!jobApplicationId) {
                            jobIdentity = "Y7V5";
                            jobApplication = read("job_applications", { job_identity: jobIdentity, with: "none" });

                            if (!jobApplication.status || jobApplication.data?.length == 0) return jobApplication;
                            jobApplicationId = (jobApplication.data[0] && jobApplication.data[0]?.id) ? jobApplication.data[0].id : "";
                        }

                        var jobApplicationActivity = read("job_application_activities", {
                            job_application_id: jobApplicationId,
                            ip_address: data.ip_address || "",
                            path: data.path || "",
                            with: "none"
                        });

                        var lastCreatedAt = (jobApplicationActivity.data && jobApplicationActivity.data[0])
                            ? jobApplicationActivity.data[0]?.created_at
                            : null;

                        if (jobApplicationActivity.status && jobApplicationActivity.data && lastCreatedAt) {
                            var lastRecordTime = new Date(lastCreatedAt).getTime();
                            var currentTime = new Date().getTime();
                            var limitTime = 5 * 60 * 1000; // 5 menit

                            if ((currentTime - lastRecordTime) < limitTime) {
                                return {
                                    status: false,
                                    message: "Ignored: Aktivitas pada job ini sudah tercatat kurang dari waktu yang telah ditentukan."
                                };
                            }
                        }

                        payload.data.job_identity = jobIdentity;
                        payload.data.job_application_id = jobApplicationId;
                        payload.data.activity_type = data.activity_type || "PAGE_VISITED";
                        payload.data.activity_date = new Date();
                        payload.data.status = (data.status !== undefined) ? data.status : 3;

                        return create("job_application_activities", payload);
                    }
                });
            }
            var val = _instance[prop];
            return typeof val === "function" ? val.bind(_instance) : val;
        }
    });
})();
