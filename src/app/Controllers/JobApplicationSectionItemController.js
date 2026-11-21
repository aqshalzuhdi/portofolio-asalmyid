var JobApplicationSectionItemController = (function () {
    var _instance;
    return new Proxy({}, {
        get: function (_, prop) {
            if (!_instance) {
                _instance = BaseController.init({
                    sheet: "job_application_section_items",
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
                });
            }
            var val = _instance[prop];
            return typeof val === "function" ? val.bind(_instance) : val;
        }
    });
})();
