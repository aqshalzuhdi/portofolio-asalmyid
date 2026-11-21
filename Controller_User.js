var UserController = BaseController.init({
  sheet: "users",
  with: [],

  store: function (ctx) {
    var validation = this._validateAndHashPassword(ctx, "create");
    if (!validation.status) return validation;

    return this.superStore(ctx);
  },

  update: function (ctx) {
    var validation = this._validateAndHashPassword(ctx, "update");
    if (!validation.status) return validation;

    return this.superUpdate(ctx);
  },

  _validateAndHashPassword: function (ctx, mode) {
    var payload = ctx.payload;

    if (payload.data && payload.data.username) {
      var username = String(payload.data.username).trim();
      payload.data.username = username;

      var user = read("users", { username: username, with_trashed: true, with: "none" });
      if (user.status && user.data && user.data.length >= 1) {
        var existing = user.data[0];
        var isCreateConflict = (mode === "create");
        var isUpdateConflict = (mode === "update" && String(existing.id) !== String(payload.data.id));

        if (isCreateConflict || isUpdateConflict) {
          return { status: false, message: "Username is already taken." };
        }
      }
    }

    if (mode === "create" && payload.data) {
      delete payload.data.session;
    }

    if (payload.data) {
      var rawPassword = payload.data.password;
      if (rawPassword !== undefined && rawPassword !== null && String(rawPassword).trim() !== "") {
        payload.data.password = Hash.make(String(rawPassword));
      } else {
        delete payload.data.password;
      }
    }

    return { status: true };
  }
});