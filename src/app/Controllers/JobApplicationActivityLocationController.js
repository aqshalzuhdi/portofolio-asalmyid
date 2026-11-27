var JobApplicationActivityLocationController = (function () {
    var _instance;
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
                    // index: function (ctx) {
                    //     return this.superIndex(ctx);
                    // }
                });
            }
            var val = _instance[prop];
            return typeof val === "function" ? val.bind(_instance) : val;
        }
    });
})();
