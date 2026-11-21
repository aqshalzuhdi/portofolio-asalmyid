/**
 * ============================================================================
 * AUTH CONTROLLER (Login, Logout & Session Verification)
 * ============================================================================
 */
var AuthController = {
  login: function (ctx) {
    var payload = ctx.payload;
    if (payload.username === undefined) {
      return { status: false, message: "Username is required" };
    }
    if (payload.password === undefined) {
      return { status: false, message: "Password is required" };
    }

    var username = String(payload.username).trim();
    var password = payload.password;

    var result = read("users", { username: username, with_password: true, with: "none" });
    if (result.status && result.data && result.data.length >= 1) {
      var data = result.data[0];
      delete data.session;

      if (Hash.check(password, data.password)) {
        var updatePayload = {};
        if (Hash.needsRehash(data.password)) {
          updatePayload.password = Hash.make(password);
        }

        var session = generateSessionKey();
        updatePayload.id = data.id;
        updatePayload.session = session;
        update("users", { data: updatePayload });

        delete data.password;
        return { status: true, session: session, data: data };
      }
    }

    return { status: false, message: "Unauthorized" };
  },

  logout: function (ctx) {
    var auth = ctx.auth;
    var userId = (auth && auth.data)
      ? (auth.data.id !== undefined ? auth.data.id : auth.data[0])
      : null;

    if (!userId) {
      return { status: false, message: "User ID not found in session." };
    }

    var logoutProcess = update("users", { data: { id: userId, session: "" } });
    if (logoutProcess.status) {
      return { status: true, message: "Successfully logout!" };
    }
    return logoutProcess;
  },

  verifySession: function (ctx) {
    return ctx.auth;
  }
};