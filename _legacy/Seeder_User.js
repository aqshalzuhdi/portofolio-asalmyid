Seeder.register("UserSeeder", {
  run: function () {
    var defaultPassword = CONFIG.getOptional("ADMIN_DEFAULT_PASSWORD", "");
    if (!defaultPassword) {
      throw new Error("ADMIN_DEFAULT_PASSWORD wajib dikonfigurasi sebelum menjalankan UserSeeder.");
    }

    var initialUsers = [
      {
        name: "Aqshal",
        username: "aqshalzuhdi",
        email: "aqshal@asal.my.id",
        password: defaultPassword
      }
    ];

    var seeded = [];
    var skipped = [];

    for (var i = 0; i < initialUsers.length; i++) {
      var user = initialUsers[i];

      var existing = read("users", {
        username: user.username,
        with_trashed: true,
        with: "none"
      });

      if (existing.status && existing.data && existing.data.length > 0) {
        skipped.push(user.username);
        Logger.log("[SKIPPED] User '" + user.username + "' sudah ada.");
        continue;
      }

      var insertRes = create("users", {
        data: {
          session: "",
          name: user.name,
          username: user.username,
          password: Hash.make(user.password),
          email: user.email
        }
      });

      if (!insertRes.status) {
        throw new Error("Gagal seed user '" + user.username + "': " + insertRes.message);
      }

      seeded.push(user.username);
    }

    return { table: "users", seeded: seeded, skipped: skipped };
  }
});