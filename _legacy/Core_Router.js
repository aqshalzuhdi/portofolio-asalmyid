/**
 * ============================================================================
 * LARAVEL-STYLE ROUTER & MIDDLEWARE KERNEL FOR GOOGLE APPS SCRIPT
 * ============================================================================
 */
var Route = (function () {
  var _routes = {};       // { routeName: [ { methods, action, middlewares, handlerSpec, options } ] }
  var _middlewareStack = [];
  var _booted = false;

  function boot() {
    if (_booted) return;
    _booted = true;
    if (typeof registerRoutes === "function") {
      registerRoutes();
    }
  }

  function currentMiddlewares() {
    var result = [];
    for (var i = 0; i < _middlewareStack.length; i++) {
      var group = _middlewareStack[i];
      for (var j = 0; j < group.length; j++) {
        if (result.indexOf(group[j]) === -1) {
          result.push(group[j]);
        }
      }
    }
    return result;
  }

  /**
   * Menyelesaikan handler dari Function, "Controller@method", atau { controller, method, args }
   * Mengembalikan null jika controller/method tidak ditemukan -> fallback 404 Not Found.
   */
  function resolveHandler(handlerSpec) {
    if (!handlerSpec) return null;

    if (typeof handlerSpec === "function") {
      return handlerSpec;
    }

    if (typeof handlerSpec === "string") {
      var parts = handlerSpec.split("@");
      if (parts.length !== 2) return null;

      var ctrlName = parts[0].trim();
      var methodName = parts[1].trim();
      var ctrlObj = globalThis[ctrlName];

      if (!ctrlObj || typeof ctrlObj !== "object") return null;
      if (typeof ctrlObj[methodName] !== "function") return null;

      return function (ctx) {
        return ctrlObj[methodName](ctx);
      };
    }

    if (typeof handlerSpec === "object") {
      var targetCtrl = typeof handlerSpec.controller === "string"
        ? globalThis[handlerSpec.controller]
        : handlerSpec.controller;

      if (!targetCtrl || typeof targetCtrl !== "object") return null;
      if (typeof targetCtrl[handlerSpec.method] !== "function") return null;

      return function (ctx) {
        var callArgs = [ctx].concat(handlerSpec.args || []);
        return targetCtrl[handlerSpec.method].apply(targetCtrl, callArgs);
      };
    }

    return null;
  }

  function register(methods, routeName, handlerSpec, options) {
    if (!_routes[routeName]) {
      _routes[routeName] = [];
    }

    var opts = options || {};
    var normalizedMethods = [];
    for (var i = 0; i < methods.length; i++) {
      normalizedMethods.push(String(methods[i]).toUpperCase());
    }

    _routes[routeName].push({
      methods: normalizedMethods,
      action: opts.action || null,
      middlewares: currentMiddlewares(),
      handlerSpec: handlerSpec,
      options: opts
    });

    return Route;
  }

  /**
   * Menentukan daftar resource action aktif berdasarkan opsi `only` / `except`
   * Mendukung nama action ("index", "store", "update", "destroy") maupun HTTP ("GET", "POST")
   */
  function resolveResourceAbilities(opts) {
    var all = ["index", "store", "update", "destroy"];

    function expandTokens(list) {
      var map = {};
      for (var i = 0; i < list.length; i++) {
        var token = String(list[i]).trim();
        var upper = token.toUpperCase();
        if (upper === "GET") {
          map.index = true;
        } else if (upper === "POST") {
          map.store = true;
          map.update = true;
          map.destroy = true;
        } else if (all.indexOf(token) !== -1) {
          map[token] = true;
        }
      }
      return map;
    }

    if (Array.isArray(opts.only)) {
      var onlyMap = expandTokens(opts.only);
      return all.filter(function (a) { return !!onlyMap[a]; });
    }

    if (Array.isArray(opts.except)) {
      var exceptMap = expandTokens(opts.except);
      return all.filter(function (a) { return !exceptMap[a]; });
    }

    return all;
  }

  return {
    middleware: function (middlewareNames, callback) {
      var list = Array.isArray(middlewareNames) ? middlewareNames : [middlewareNames];
      _middlewareStack.push(list);
      try {
        callback();
      } finally {
        _middlewareStack.pop();
      }
      return Route;
    },

    get: function (routeName, handlerSpec, options) {
      return register(["GET"], routeName, handlerSpec, options);
    },

    post: function (routeName, handlerSpec, options) {
      return register(["POST"], routeName, handlerSpec, options);
    },

    put: function (routeName, handlerSpec, options) {
      return register(["PUT"], routeName, handlerSpec, options);
    },

    patch: function (routeName, handlerSpec, options) {
      return register(["PATCH"], routeName, handlerSpec, options);
    },

    delete: function (routeName, handlerSpec, options) {
      return register(["DELETE"], routeName, handlerSpec, options);
    },

    match: function (methods, routeName, handlerSpec, options) {
      return register(methods, routeName, handlerSpec, options);
    },

    resource: function (routeName, controller, options) {
      var ctrl = controller;
      var opts = options || {};

      if (
        ctrl &&
        typeof ctrl === "object" &&
        typeof ctrl.index !== "function" &&
        typeof ctrl.store !== "function"
      ) {
        opts = ctrl;
        ctrl = null;
      }

      var abilities = resolveResourceAbilities(opts);

      if (abilities.indexOf("index") !== -1) {
        register(["GET"], routeName, {
          controller: ctrl,
          method: "index",
          args: [opts]
        }, Object.assign({}, opts, { action: null }));
      }

      if (abilities.indexOf("store") !== -1) {
        register(["POST"], routeName, {
          controller: ctrl,
          method: "store",
          args: [opts]
        }, Object.assign({}, opts, { action: "create" }));
      }

      if (abilities.indexOf("update") !== -1) {
        register(["POST"], routeName, {
          controller: ctrl,
          method: "update",
          args: [opts]
        }, Object.assign({}, opts, { action: "update" }));

        register(["PUT", "PATCH"], routeName, {
          controller: ctrl,
          method: "update",
          args: [opts]
        }, Object.assign({}, opts, { action: null }));
      }

      if (abilities.indexOf("destroy") !== -1) {
        register(["POST"], routeName, {
          controller: ctrl,
          method: "destroy",
          args: [opts]
        }, Object.assign({}, opts, { action: "delete" }));

        register(["DELETE"], routeName, {
          controller: ctrl,
          method: "destroy",
          args: [opts]
        }, Object.assign({}, opts, { action: null }));
      }

      return Route;
    },

    /**
     * Menyelesaikan route -> 200 OK, 404 Not Found (route/controller tidak ada), atau 405
     */
    resolve: function (routeName, method, action) {
      boot();

      var entries = _routes[routeName];
      if (!entries || entries.length === 0) {
        return { statusCode: 404, message: "404 Not Found" };
      }

      var validEntries = [];
      for (var v = 0; v < entries.length; v++) {
        var resolvedFn = resolveHandler(entries[v].handlerSpec);
        if (resolvedFn) {
          validEntries.push({
            methods: entries[v].methods,
            action: entries[v].action,
            middlewares: entries[v].middlewares,
            options: entries[v].options,
            handler: resolvedFn
          });
        }
      }

      // Jika file/objek controller tidak ada -> dianggap 404 Not Found
      if (validEntries.length === 0) {
        return { statusCode: 404, message: "404 Not Found" };
      }

      var allowedMethodsMap = {};
      var methodMatches = [];

      for (var i = 0; i < validEntries.length; i++) {
        var entry = validEntries[i];
        for (var m = 0; m < entry.methods.length; m++) {
          allowedMethodsMap[entry.methods[m]] = true;
        }
        if (entry.methods.indexOf(method) !== -1) {
          methodMatches.push(entry);
        }
      }

      if (methodMatches.length === 0) {
        var allowedList = Object.keys(allowedMethodsMap).join(", ");
        return {
          statusCode: 405,
          message: "405 Method Not Allowed. Allowed methods: " + allowedList
        };
      }

      var matchedEntry = null;
      for (var j = 0; j < methodMatches.length; j++) {
        if (methodMatches[j].action && methodMatches[j].action === action) {
          matchedEntry = methodMatches[j];
          break;
        }
      }

      if (!matchedEntry) {
        for (var k = 0; k < methodMatches.length; k++) {
          if (!methodMatches[k].action) {
            matchedEntry = methodMatches[k];
            break;
          }
        }
      }

      if (!matchedEntry) {
        var allowedActions = [];
        for (var a = 0; a < methodMatches.length; a++) {
          if (methodMatches[a].action && allowedActions.indexOf(methodMatches[a].action) === -1) {
            allowedActions.push(methodMatches[a].action);
          }
        }
        return {
          statusCode: 400,
          message: "Action tidak valid. Allowed actions: " + allowedActions.join(", ")
        };
      }

      return { statusCode: 200, route: matchedEntry };
    }
  };
})();

/**
 * ============================================================================
 * MIDDLEWARE REGISTRY
 * ============================================================================
 */
var Middlewares = {
  auth: function (ctx) {
    var isPostLike = ctx.method !== "GET";
    var authResult = middlewareAuth(ctx.event, isPostLike);
    if (!authResult || !authResult.status) {
      return {
        passed: false,
        response: authResult || { status: false, message: "Unauthorized" }
      };
    }
    ctx.auth = authResult;
    return { passed: true };
  }
};

/**
 * ============================================================================
 * HTTP KERNEL & SECURITY HELPERS
 * ============================================================================
 */
function stripForbiddenClientParams(obj) {
  if (!obj || typeof obj !== "object") return obj;
  var cleaned = Object.assign({}, obj);

  Object.keys(cleaned).forEach(function (key) {
    var lowerKey = String(key).toLowerCase().trim();
    if (lowerKey === "with" || /^with\[/.test(lowerKey)) {
      delete cleaned[key];
    }
  });

  if (cleaned.data && typeof cleaned.data === "object") {
    delete cleaned.data.with;
  }

  return cleaned;
}

function buildReadFilter(params) {
  var flt = {};
  for (var key in params) {
    var matchNested = key.match(/^filter\[([^\]]+)\]\[([^\]]+)\]$/);
    var matchSingle = key.match(/^filter\[([^\]]+)\]$/);

    if (matchNested) {
      var field = matchNested[1];
      var prop = matchNested[2];
      if (!flt[field]) flt[field] = {};
      flt[field][prop] = params[key];
    } else if (matchSingle) {
      flt[matchSingle[1]] = params[key];
    } else if (!key.startsWith("filter")) {
      flt[key] = params[key];
    }
  }
  return flt;
}

function dispatchHttpRequest(e, defaultMethod) {
  try {
    if (!e || !e.parameter) {
      return handleResponse({ status: false, message: "Parameter must be filled!" });
    }

    var rawPayload = {};
    if (defaultMethod === "POST") {
      if (e.postData && e.postData.contents) {
        try {
          rawPayload = JSON.parse(e.postData.contents);
        } catch (parseErr) {
          rawPayload = e.parameter || {};
        }
      } else {
        rawPayload = e.parameter || {};
      }
    }

    var rawMethod = (e.parameter._method || rawPayload._method || defaultMethod).toString().toUpperCase();

    if (rawMethod === "OPTIONS") {
      return handleResponse({ status: true, code: 204, message: "OK" });
    }

    var routeName = e.parameter.route;
    if (!routeName) {
      return handleResponse({ status: false, code: 404, message: "404 Not Found" });
    }

    var params = stripForbiddenClientParams(sanitizeClientPayload(e.parameter));
    var payload = defaultMethod === "POST"
      ? stripForbiddenClientParams(sanitizeClientPayload(rawPayload))
      : {};

    var action = payload.action || params.action || "";

    var resolution = Route.resolve(routeName, rawMethod, action);
    if (resolution.statusCode !== 200) {
      return handleResponse({
        status: false,
        code: resolution.statusCode,
        message: resolution.message
      });
    }

    var matchedRoute = resolution.route;
    var context = {
      event: e,
      route: routeName,
      method: rawMethod,
      action: action,
      params: params,
      payload: payload,
      auth: null
    };

    for (var m = 0; m < matchedRoute.middlewares.length; m++) {
      var mwName = matchedRoute.middlewares[m];
      var mwFn = Middlewares[mwName];
      if (typeof mwFn === "function") {
        var mwResult = mwFn(context);
        if (!mwResult.passed) {
          return handleResponse(mwResult.response);
        }
      }
    }

    var result = matchedRoute.handler(context);
    return handleResponse(result);
  } catch (error) {
    return handleResponse({ status: false, message: error.message });
  }
}
