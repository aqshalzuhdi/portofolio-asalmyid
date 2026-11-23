/**
 * ============================================================================
 * BASE CONTROLLER (Initializer untuk Resource Methods: index, store, update, destroy)
 * ============================================================================
 */
var BaseController = {
  init: function (config) {
    var cfg = config || {};
    var defaultSheet = cfg.sheet || null;
    var defaultWith = Array.isArray(cfg.with) ? cfg.with : [];

    function defaultIndex(ctx, routeOpts) {
      var opts = routeOpts || {};
      var targetSheet = opts.sheet || this.sheet;
      if (!targetSheet) {
        return { status: false, code: 404, message: "404 Not Found" };
      }

      var relations = (opts.with !== undefined) ? opts.with : this.with;
      var flt = buildReadFilter(ctx.params);
      flt.with = (Array.isArray(relations) && relations.length > 0) ? relations : "none";

      var page = ctx.params.page || 1;
      var perPage = ctx.params.per_page || 10;
      var sort = ctx.params.sort || null;

      return read(targetSheet, flt, page, perPage, sort);
    }

    function defaultStore(ctx, routeOpts) {
      var opts = routeOpts || {};
      var targetSheet = opts.sheet || this.sheet;
      if (!targetSheet) {
        return { status: false, code: 404, message: "404 Not Found" };
      }

      if (ctx.payload.data === undefined) {
        return { status: false, message: "Payload must be filled!" };
      }

      return create(targetSheet, ctx.payload);
    }

    function defaultUpdate(ctx, routeOpts) {
      var opts = routeOpts || {};
      var targetSheet = opts.sheet || this.sheet;
      if (!targetSheet) {
        return { status: false, code: 404, message: "404 Not Found" };
      }

      if (ctx.payload.data === undefined) {
        return { status: false, message: "Payload must be filled!" };
      }

      return update(targetSheet, ctx.payload);
    }

    function defaultDestroy(ctx, routeOpts) {
      var opts = routeOpts || {};
      var targetSheet = opts.sheet || this.sheet;
      if (!targetSheet) {
        return { status: false, code: 404, message: "404 Not Found" };
      }

      var targetId = ctx.payload.id !== undefined ? ctx.payload.id : ctx.params.id;
      if (targetId === undefined) {
        return { status: false, message: "Payload id is required" };
      }

      return destroy(targetSheet, targetId);
    }

    var controller = {
      sheet: defaultSheet,
      with: defaultWith,

      // Method bawaan (dapat di-override secara individual di masing-masing controller)
      index: typeof cfg.index === "function" ? cfg.index : defaultIndex,
      store: typeof cfg.store === "function" ? cfg.store : defaultStore,
      update: typeof cfg.update === "function" ? cfg.update : defaultUpdate,
      destroy: typeof cfg.destroy === "function" ? cfg.destroy : defaultDestroy,

      // Parent method saat melakukan override
      superIndex: defaultIndex,
      superStore: defaultStore,
      superUpdate: defaultUpdate,
      superDestroy: defaultDestroy
    };

    var reservedKeys = {
      sheet: true,
      with: true,
      index: true,
      store: true,
      update: true,
      destroy: true
    };

    Object.keys(cfg).forEach(function (key) {
      if (!reservedKeys[key] && typeof cfg[key] === "function") {
        controller[key] = cfg[key];
      }
    });

    return controller;
  }
};