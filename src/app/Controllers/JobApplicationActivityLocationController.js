var JobApplicationActivityLocationController = (function () {
    var _instance;

    function _parseRawPayload(item) {
        if (!item || typeof item !== "object") return item;

        if (typeof item.raw_payload === "string") {
            var trimmed = item.raw_payload.trim();
            if (trimmed === "") {
                item.raw_payload = null;
            } else {
                try {
                    item.raw_payload = JSON.parse(trimmed);
                } catch (_) {}
            }
        }

        return item;
    }

    return new Proxy({}, {
        get: function (_, prop) {
            if (!_instance) {
                _instance = BaseController.init({
                    sheet: "job_application_activity_locations",
                    with: [],

                    // Lifecycle hooks: beforeStore, afterStore, beforeUpdate, afterUpdate, beforeDestroy, afterDestroy
                    // beforeStore: function (ctx) {
                    //     return { status: true };
                    // },

                    // Override resource methods: index, store, update, destroy, restore, forceDelete
                    index: function (ctx) {
                        var result = this.superIndex(ctx);

                        if (result && result.status && Array.isArray(result.data)) {
                            result.data = result.data.map(function (row) {
                                if (row && Array.isArray(row.items)) {
                                    row.items = row.items.map(_parseRawPayload);
                                    return row;
                                }
                                return _parseRawPayload(row);
                            });
                        }

                        return result;
                    },

                    detail: function (ctx) {
                        var routeParams = (ctx && ctx.routeParams) || {};
                        var params = (ctx && ctx.params) || {};

                        var jobApplicationActivityId = routeParams.job_application_activity_id !== undefined
                            ? routeParams.job_application_activity_id
                            : (params.job_application_activity_id !== undefined ? params.job_application_activity_id : "");

                        var ipAddress = routeParams.ip_address !== undefined
                            ? routeParams.ip_address
                            : (params.ip_address !== undefined ? params.ip_address : "");

                        if (String(jobApplicationActivityId).trim() === "" && String(ipAddress).trim() === "") {
                            return { status: false, code: 422, message: "job_application_activity_id or ip_address is required." };
                        }

                        var queryParams = Object.assign({}, params, {
                            page: 1,
                            per_page: 1
                        });

                        if (String(jobApplicationActivityId).trim() !== "") {
                            queryParams.job_application_activity_id = jobApplicationActivityId;
                        }
                        if (String(ipAddress).trim() !== "") {
                            queryParams.ip_address = ipAddress;
                        }

                        var queryCtx = Object.assign({}, ctx, { params: queryParams });
                        var result = this.superIndex(queryCtx);

                        if (!result || result.status === false || !Array.isArray(result.data) || result.data.length === 0) {
                            return { status: false, code: 404, message: "Data not available" };
                        }

                        var item = _parseRawPayload(result.data[0]);
                        return { status: true, code: 200, data: item };
                    }
                });
            }
            var val = _instance[prop];
            return typeof val === "function" ? val.bind(_instance) : val;
        }
    });
})();
